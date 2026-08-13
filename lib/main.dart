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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Placeholder list — will hold Listing objects once we build that class
  List<dynamic> listings = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lost and Found'),
      ),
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
                return ListTile(
                  title: Text('Listing #$index'),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Will open the create form in a later step
        },
        tooltip: 'Add Listing',
        child: const Icon(Icons.add),
      ),
    );
  }
}