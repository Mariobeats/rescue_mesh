import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactPickerScreen extends StatefulWidget {
  const ContactPickerScreen({super.key});

  @override
  State<ContactPickerScreen> createState() => _ContactPickerScreenState();
}

class _ContactPickerScreenState extends State<ContactPickerScreen> {
  List<Contact> allContacts = [];
  List<Contact> selectedContacts = [];
  List<Contact> filteredContacts = [];
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadContacts();
    searchController.addListener(() {
      filterContacts();
    });
  }

  Future<void> loadContacts() async {
    bool permission = await FlutterContacts.requestPermission();

    if (!permission) {
      debugPrint("Contact permission denied");
    } else {
      debugPrint("Contact permission granted");
    }

    if (permission) {
      allContacts = await FlutterContacts.getContacts(withProperties: true);

      filteredContacts = allContacts;

      await loadSavedContacts();

      if (!mounted) return;
      setState(() {});
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Contact permission denied")),
      );
    }
  }

  Future<void> loadSavedContacts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedNumbers = prefs.getStringList('contacts') ?? [];

    selectedContacts = allContacts.where((contact) {
      if (contact.phones.isEmpty) return false;
      return savedNumbers.contains(contact.phones.first.number);
    }).toList();
  }

  void filterContacts() {
    String query = searchController.text.toLowerCase();

    setState(() {
      filteredContacts = allContacts.where((contact) {
        return contact.displayName.toLowerCase().contains(query);
      }).toList();
    });
  }

  void toggleContact(Contact contact) {
    setState(() {
      final exists = selectedContacts.any((c) =>
          c.phones.isNotEmpty &&
          contact.phones.isNotEmpty &&
          c.phones.first.number == contact.phones.first.number);

      if (exists) {
        selectedContacts.removeWhere((c) =>
            c.phones.isNotEmpty &&
            contact.phones.isNotEmpty &&
            c.phones.first.number == contact.phones.first.number);
      } else {
        selectedContacts.add(contact);
      }
    });
  }

  Future<void> saveSelected() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<String> numbers = selectedContacts
        .where((c) => c.phones.isNotEmpty)
        .map((c) => c.phones.first.number)
        .toSet()
        .toList();

    await prefs.setStringList('contacts', numbers);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Contacts"),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: saveSelected,
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search contacts...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredContacts.isEmpty
                ? const Center(child: Text("No contacts"))
                : ListView.builder(
                    itemCount: filteredContacts.length,
                    itemBuilder: (context, index) {
                      final contact = filteredContacts[index];
                      final isSelected = selectedContacts.any((c) =>
                          c.phones.isNotEmpty &&
                          contact.phones.isNotEmpty &&
                          c.phones.first.number ==
                              contact.phones.first.number);

                      return ListTile(
                        title: Text(contact.displayName),
                        subtitle: Text(
                          contact.phones.isNotEmpty
                              ? contact.phones.first.number
                              : "No number",
                        ),
                        trailing: Checkbox(
                          value: isSelected,
                          onChanged: (_) => toggleContact(contact),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
