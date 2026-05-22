import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'contact_list_screen.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  TextEditingController numberController = TextEditingController();

  Future<void> pickPhoneContact() async {
    if (!await FlutterContacts.requestPermission()) {
      showMessage("Contacts permission denied");
      return;
    }

    final contact = await FlutterContacts.openExternalPick();

    if (contact != null && contact.phones.isNotEmpty) {
      String phone = contact.phones.first.number.replaceAll(RegExp(r'[^0-9+]'), '');

      if (!phone.startsWith('+91')) {
        if (phone.startsWith('91')) {
          phone = '+$phone';
        } else if (phone.length == 10) {
          phone = '+91$phone';
        }
      }

      setState(() {
        numberController.text = phone;
      });
    }
  }

  Future<void> saveContact() async {
  String number = numberController.text.trim();

  if (number.isEmpty) {
    showMessage("Enter phone number");
    return;
  }

  if (!RegExp(r'^\+91[0-9]{10}$').hasMatch(number)) {
    showMessage("Enter valid number (+91XXXXXXXXXX)");
    return;
  }

  SharedPreferences prefs = await SharedPreferences.getInstance();
  List<String> contacts = prefs.getStringList('contacts') ?? [];

  if (contacts.contains(number)) {
    showMessage("Number already saved");
    return;
  }

  contacts.add(number);
  await prefs.setStringList('contacts', contacts);

  numberController.clear();

  showMessage("Contact Saved ✅");
}
void showMessage(String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg)),
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text("Add Contact"),
  actions: [
    IconButton(
      icon: const Icon(Icons.list),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ContactListScreen(),
          ),
        );
      },
    )
  ],
),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: numberController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                hintText: "+91XXXXXXXXXX",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: pickPhoneContact,
              icon: const Icon(Icons.contacts),
              label: const Text("Import from Phone Contacts"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveContact,
              child: const Text("Save Contact"),
            )
          ],
        ),
      ),
    );
  }
}