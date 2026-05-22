package com.example.rescue_mesh

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothServerSocket
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.UUID
import java.util.concurrent.atomic.AtomicBoolean

class MainActivity : FlutterActivity() {
    private val methodChannelName = "rescue_mesh/classic_mesh"
    private val incomingChannelName = "rescue_mesh/classic_mesh/incoming"
    private val serviceName = "RescueMesh"
    private val meshUuid: UUID = UUID.fromString("12345678-1234-1234-1234-123456789abc")
    private val mainHandler = Handler(Looper.getMainLooper())
    private val serverRunning = AtomicBoolean(false)

    private var eventSink: EventChannel.EventSink? = null
    private var serverSocket: BluetoothServerSocket? = null
    private var serverThread: Thread? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            incomingChannelName
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            methodChannelName
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startForegroundService" -> {
                    startMeshForegroundService()
                    result.success(true)
                }
                "startServer" -> {
                    startServer()
                    result.success(true)
                }
                "stopServer" -> {
                    stopServer()
                    result.success(true)
                }
                "sendMessage" -> {
                    val address = call.argument<String>("address")
                    val message = call.argument<String>("message")

                    if (address.isNullOrBlank() || message.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }

                    Thread {
                        val sent = sendMessage(address, message)
                        mainHandler.post { result.success(sent) }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun bluetoothAdapter(): BluetoothAdapter? {
        val manager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        return manager.adapter
    }

    private fun hasBluetoothConnectPermission(): Boolean {
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            ActivityCompat.checkSelfPermission(
                this,
                Manifest.permission.BLUETOOTH_CONNECT
            ) == PackageManager.PERMISSION_GRANTED
    }

    private fun startServer() {
        if (!hasBluetoothConnectPermission() || serverRunning.getAndSet(true)) return

        serverThread = Thread {
            try {
                serverSocket = bluetoothAdapter()
                    ?.listenUsingRfcommWithServiceRecord(serviceName, meshUuid)

                while (serverRunning.get()) {
                    val socket = serverSocket?.accept() ?: break

                    Thread {
                        try {
                            BufferedReader(InputStreamReader(socket.inputStream)).use { reader ->
                                var line = reader.readLine()
                                while (line != null) {
                                    val packet = line.trim()
                                    if (packet.isNotEmpty()) {
                                        mainHandler.post { eventSink?.success(packet) }
                                    }
                                    line = reader.readLine()
                                }
                            }
                        } catch (_: Exception) {
                        } finally {
                            try {
                                socket.close()
                            } catch (_: Exception) {
                            }
                        }
                    }.start()
                }
            } catch (_: Exception) {
            } finally {
                serverRunning.set(false)
                try {
                    serverSocket?.close()
                } catch (_: Exception) {
                }
            }
        }

        serverThread?.start()
    }

    private fun stopServer() {
        serverRunning.set(false)
        try {
            serverSocket?.close()
        } catch (_: Exception) {
        }
        serverSocket = null
    }

    private fun sendMessage(address: String, message: String): Boolean {
        if (!hasBluetoothConnectPermission()) return false

        return try {
            val adapter = bluetoothAdapter() ?: return false
            adapter.cancelDiscovery()

            val device = adapter.getRemoteDevice(address)
            val socket = device.createRfcommSocketToServiceRecord(meshUuid)
            socket.connect()
            socket.outputStream.write((message + "\n").toByteArray(Charsets.UTF_8))
            socket.outputStream.flush()
            socket.close()
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun startMeshForegroundService() {
        val intent = Intent(this, MeshForegroundService::class.java)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            ContextCompat.startForegroundService(this, intent)
        } else {
            startService(intent)
        }
    }
}
