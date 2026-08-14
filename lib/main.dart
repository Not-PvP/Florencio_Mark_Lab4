import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost and Found',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.orange[50],
        textTheme: GoogleFonts.fredokaTextTheme(),
      ),
      home: const HomeScreen(),
    );
  }
}

class Listing {
  String id;
  String type;
  String category;
  String description;
  String location;
  DateTime date;
  bool claimed;

  Listing({
    required this.id,
    required this.type,
    required this.category,
    required this.description,
    required this.location,
    required this.date,
    this.claimed = false,
  });
}

const List<String> kCategories = [
  'Electronics',
  'Clothing & Accessories',
  'Documents & IDs',
  'Keys',
  'Bags & Wallets',
  'Other',
];

const List<String> kMonthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime date) {
  return '${kMonthNames[date.month - 1]} ${date.day}, ${date.year}';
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
  String? selectedCategory;
  DateTime selectedDate = DateTime.now();

  Future<void> pickDate(void Function(void Function()) setDialogState) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: Colors.deepOrange),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setDialogState(() {
        selectedDate = picked;
      });
    }
  }

  void openListingDialog({Listing? listing}) {
    editingListing = listing;

    if (listing != null) {
      descriptionController.text = listing.description;
      locationController.text = listing.location;
      selectedType = listing.type;
      selectedCategory = listing.category;
      selectedDate = listing.date;
    } else {
      descriptionController.clear();
      locationController.clear();
      selectedType = null;
      selectedCategory = null;
      selectedDate = DateTime.now();
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            editingListing == null ? 'Add Listing' : 'Edit Listing',
            style: GoogleFonts.fredoka(
              fontWeight: FontWeight.w600,
              color: Colors.deepOrange[700],
            ),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FormField<String>(
                    initialValue: selectedType,
                    validator: (value) {
                      if (selectedType == null) {
                        return 'Please select Lost or Found';
                      }
                      return null;
                    },
                    builder: (fieldState) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                              border: fieldState.hasError
                                  ? Border.all(
                                      color: Colors.red[700]!,
                                      width: 1.2,
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _typeSegment(
                                    label: 'Lost',
                                    icon: Icons.search_rounded,
                                    selected: selectedType == 'Lost',
                                    onTap: () {
                                      setDialogState(() {
                                        selectedType = 'Lost';
                                      });
                                      fieldState.didChange('Lost');
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: _typeSegment(
                                    label: 'Found',
                                    icon: Icons.celebration_rounded,
                                    selected: selectedType == 'Found',
                                    onTap: () {
                                      setDialogState(() {
                                        selectedType = 'Found';
                                      });
                                      fieldState.didChange('Found');
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (fieldState.hasError)
                            Padding(
                              padding: const EdgeInsets.only(left: 12, top: 6),
                              child: Text(
                                fieldState.errorText!,
                                style: TextStyle(
                                  color: Colors.red[700],
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descriptionController,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.deepOrange),
                      ),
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
                    decoration: InputDecoration(
                      labelText: 'Location',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.deepOrange),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a location';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => pickDate(setDialogState),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                        ),
                      ),
                      child: Text(
                        formatDate(selectedDate),
                        style: GoogleFonts.fredoka(fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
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
                selectedCategory = null;
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.fredoka(color: Colors.grey[700]),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                if (editingListing == null) {
                  addListing();
                } else {
                  updateListing();
                }
              },
              child: Text(
                'Save',
                style: GoogleFonts.fredoka(fontWeight: FontWeight.w600),
              ),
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
            category: selectedCategory!,
            description: descriptionController.text.trim(),
            location: locationController.text.trim(),
            date: selectedDate,
          ),
        );
      });

      descriptionController.clear();
      locationController.clear();
      selectedType = null;
      selectedCategory = null;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Listing added'),
          backgroundColor: Colors.deepOrange,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void updateListing() {
    if (formKey.currentState!.validate()) {
      setState(() {
        editingListing!.type = selectedType!;
        editingListing!.category = selectedCategory!;
        editingListing!.description = descriptionController.text.trim();
        editingListing!.location = locationController.text.trim();
        editingListing!.date = selectedDate;
      });

      descriptionController.clear();
      locationController.clear();
      selectedType = null;
      selectedCategory = null;
      editingListing = null;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Listing updated'),
          backgroundColor: Colors.deepOrange,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void toggleClaimed(Listing listing) {
    setState(() {
      listing.claimed = !listing.claimed;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          listing.claimed ? 'Marked as claimed' : 'Marked as unclaimed',
        ),
        backgroundColor: Colors.deepOrange,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void deleteListing(Listing listing) {
    setState(() {
      listings.remove(listing);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Listing deleted'),
        backgroundColor: Colors.red[700],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void confirmDelete(Listing listing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete this listing?',
          style: GoogleFonts.fredoka(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to delete "${listing.description}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              'Cancel',
              style: GoogleFonts.fredoka(color: Colors.grey[700]),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              deleteListing(listing);
              Navigator.pop(context);
            },
            child: Text(
              'Delete',
              style: GoogleFonts.fredoka(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // Lost items lean red/orange, Found items lean amber/yellow — keeps the
  // whole app inside one warm palette instead of the old red/green split.
  Widget _typeBadge(bool isLost) {
    final colors = isLost
        ? [Colors.red[600]!, Colors.deepOrange[400]!]
        : [Colors.orange[400]!, Colors.amber[600]!];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.first.withOpacity(0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        isLost ? 'LOST' : 'FOUND',
        style: GoogleFonts.fredoka(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _claimedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'CLAIMED',
        style: GoogleFonts.fredoka(
          color: Colors.grey[700],
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _typeSegment({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = label == 'Lost'
        ? [Colors.red[600]!, Colors.deepOrange[400]!]
        : [Colors.orange[400]!, Colors.amber[600]!];

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? LinearGradient(colors: colors) : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.fredoka(
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            elevation: 0,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Text(
                'Lost and Found',
                style: GoogleFonts.fredoka(
                  fontWeight: FontWeight.w600,
                  fontSize: 30,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.red[700]!,
                      Colors.deepOrange,
                      Colors.orange[400]!,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.travel_explore_rounded,
                      size: 90,
                      color: Colors.white.withOpacity(0.18),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (listings.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Colors.amber[100]!, Colors.orange[100]!],
                        ),
                      ),
                      child: Icon(
                        Icons.inventory_2_rounded,
                        size: 56,
                        color: Colors.deepOrange[300],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'No listings yet',
                      style: GoogleFonts.fredoka(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the + button to add a lost or found item.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              // SliverReorderableList lets each row be dragged up/down to
              // reprioritize, while staying inside the same CustomScrollView
              // as the SliverAppBar (a plain ReorderableListView can't mix
              // with other slivers like that).
              sliver: SliverReorderableList(
                itemCount: listings.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) {
                      newIndex -= 1;
                    }
                    final item = listings.removeAt(oldIndex);
                    listings.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final listing = listings[index];
                  final isLost = listing.type == 'Lost';
                  final accent = isLost ? Colors.red[600]! : Colors.amber[700]!;

                  return Container(
                    key: ValueKey(listing.id),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: listing.claimed ? Colors.grey[100] : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border(left: BorderSide(color: accent, width: 6)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    // SliverReorderableList lifts the dragged row into an
                    // Overlay while it's being moved, which sits outside the
                    // Scaffold's Material — without this, ListTile throws
                    // "No Material widget found" the moment you start
                    // dragging. Wrapping the row itself keeps it self-
                    // contained, transparent so it doesn't cover the
                    // Container's rounded background/shadow above.
                    child: Material(
                      type: MaterialType.transparency,
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: Opacity(
                        opacity: listing.claimed ? 0.55 : 1.0,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isLost
                                ? Colors.red[50]
                                : Colors.amber[50],
                            child: Icon(
                              isLost
                                  ? Icons.search_rounded
                                  : Icons.celebration_rounded,
                              color: isLost
                                  ? Colors.red[600]
                                  : Colors.amber[800],
                            ),
                          ),
                          title: Text(
                            listing.description,
                            style: GoogleFonts.fredoka(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              decoration: listing.claimed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.place_rounded,
                                      size: 14,
                                      color: Colors.grey[500],
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        listing.location,
                                        style: GoogleFonts.fredoka(
                                          color: Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.local_offer_rounded,
                                      size: 14,
                                      color: Colors.grey[500],
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        listing.category,
                                        style: GoogleFonts.fredoka(
                                          color: Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_rounded,
                                      size: 13,
                                      color: Colors.grey[500],
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        formatDate(listing.date),
                                        style: GoogleFonts.fredoka(
                                          color: Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          isThreeLine: true,
                          onTap: () {
                            openListingDialog(listing: listing);
                          },
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Drag handle: only this part of the row starts a
                              // reorder, so tapping the rest of the card still
                              // opens the edit dialog as before.
                              ReorderableDragStartListener(
                                index: index,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Icon(
                                    Icons.drag_indicator_rounded,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              ),
                              listing.claimed
                                  ? _claimedBadge()
                                  : _typeBadge(isLost),
                              IconButton(
                                icon: Icon(
                                  listing.claimed
                                      ? Icons.undo_rounded
                                      : Icons.task_alt_rounded,
                                  color: Colors.grey[600],
                                ),
                                tooltip: listing.claimed
                                    ? 'Mark as unclaimed'
                                    : 'Mark as claimed',
                                onPressed: () {
                                  toggleClaimed(listing);
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.grey[600],
                                ),
                                onPressed: () {
                                  confirmDelete(listing);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: SizedBox(
        // A custom-sized circular button (68px) instead of the stock
        // FloatingActionButton — the widget's own small/default/large
        // presets (40/56/96) don't have anything in between, and 96 read as
        // too big. Material + InkWell gives the same ripple/elevation feel
        // at whatever size we want.
        width: 68,
        height: 68,
        child: Material(
          shape: const CircleBorder(),
          elevation: 4,
          shadowColor: Colors.deepOrange.withOpacity(0.4),
          child: Ink(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.orange, Colors.deepOrange],
              ),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                openListingDialog();
              },
              child: const Center(
                child: Icon(Icons.add_rounded, color: Colors.white, size: 30),
              ),
            ),
          ),
        ),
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
