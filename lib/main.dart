import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost and Found',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomeScreen(),
    );
  }
}

class Listing {
  String id;
  String type;
  String description;
  String location;

  Listing({
    required this.id,
    required this.type,
    required this.description,
    required this.location,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Listing> listings = [];

  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  Listing? editingListing;
  String? selectedType;

  void openListingDialog({Listing? listing}) {
    editingListing = listing;

    if (listing != null) {
      descriptionController.text = listing.description;
      locationController.text = listing.location;
      selectedType = listing.type;
    } else {
      descriptionController.clear();
      locationController.clear();
      selectedType = null;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(editingListing == null ? 'Add Listing' : 'Edit Listing'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Lost', child: Text('Lost')),
                    DropdownMenuItem(value: 'Found', child: Text('Found')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      selectedType = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select Lost or Found';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a location';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                descriptionController.clear();
                locationController.clear();
                editingListing = null;
                selectedType = null;
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (editingListing == null) {
                  addListing();
                } else {
                  updateListing();
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void addListing() {
    if (formKey.currentState!.validate()) {
      setState(() {
        listings.add(
          Listing(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            type: selectedType!,
            description: descriptionController.text.trim(),
            location: locationController.text.trim(),
          ),
        );
      });

      descriptionController.clear();
      locationController.clear();
      selectedType = null;

      Navigator.pop(context);
    }
  }

  void updateListing() {
    if (formKey.currentState!.validate()) {
      setState(() {
        editingListing!.type = selectedType!;
        editingListing!.description = descriptionController.text.trim();
        editingListing!.location = locationController.text.trim();
      });

      descriptionController.clear();
      locationController.clear();
      selectedType = null;
      editingListing = null;

      Navigator.pop(context);
    }
  }

  void deleteListing(Listing listing) {
    setState(() {
      listings.remove(listing);
    });
  }

  void confirmDelete(Listing listing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this listing?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              deleteListing(listing);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lost and Found')),
      body: listings.isEmpty
          ? const Center(
              child: Text(
                'No listings yet.\nTap + to add a lost or found item.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: listings.length,
              itemBuilder: (context, index) {
                final listing = listings[index];
                return ListTile(
                  title: Text(listing.description),
                  subtitle: Text(listing.location),
                  onTap: () {
                    openListingDialog(listing: listing);
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      confirmDelete(listing);
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openListingDialog();
        },
        tooltip: 'Add Listing',
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    descriptionController.dispose();
    locationController.dispose();
    super.dispose();
  }
}