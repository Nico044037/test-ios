import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(PocketToolkitApp(prefs: prefs));
}

class PocketToolkitApp extends StatelessWidget {
  const PocketToolkitApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Pocket Toolkit',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF7665E8),
          ),
        ),
        home: ToolkitHome(prefs: prefs),
      );
}

class ToolkitHome extends StatefulWidget {
  const ToolkitHome({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<ToolkitHome> createState() => _ToolkitHomeState();
}

class _ToolkitHomeState extends State<ToolkitHome> {
  int tab = 0;
  int taps = 0;
  List<String> notes = [];

  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    taps = widget.prefs.getInt('taps') ?? 0;
    notes = widget.prefs.getStringList('notes') ?? [];
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> addNote() async {
    final value = noteController.text.trim();
    if (value.isEmpty) return;

    setState(() {
      notes.insert(0, value);
      noteController.clear();
    });

    await widget.prefs.setStringList('notes', notes);
  }

  Future<void> increment() async {
    setState(() => taps++);
    await widget.prefs.setInt('taps', taps);
  }

  Future<void> reset() async {
    setState(() => taps = 0);
    await widget.prefs.setInt('taps', 0);
  }

  Future<void> deleteNote(int index) async {
    setState(() => notes.removeAt(index));
    await widget.prefs.setStringList('notes', notes);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [homePage(), notesPage(), counterPage()];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pocket Toolkit',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(Icons.bolt_rounded),
          )
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: pages[tab],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            selectedIcon: Icon(Icons.sticky_note_2),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app),
            label: 'Counter',
          ),
        ],
      ),
    );
  }

  Widget homePage() => ListView(
        key: const ValueKey('home'),
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7665E8),
                  Color(0xFFB078E8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.waving_hand,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(height: 18),
                Text(
                  'Your little\nproductivity space.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'A useful app to test your new iOS build.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'QUICK OVERVIEW',
            style: TextStyle(
              letterSpacing: 1.2,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: statCard(
                  'Saved notes',
                  '${notes.length}',
                  Icons.sticky_note_2,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: statCard(
                  'Button taps',
                  '$taps',
                  Icons.touch_app,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'TOOLS',
            style: TextStyle(
              letterSpacing: 1.2,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          toolTile(
            'Quick Notes',
            'Save reminders on your device',
            Icons.sticky_note_2,
            () => setState(() => tab = 1),
          ),
          const SizedBox(height: 10),
          toolTile(
            'Tap Counter',
            'Test buttons and saved settings',
            Icons.touch_app,
            () => setState(() => tab = 2),
          ),
          const SizedBox(height: 18),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.phone_iphone),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Notes and counter are stored locally and persist after restarting.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

  Widget notesPage() => ListView(
        key: const ValueKey('notes'),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Quick Notes',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text('Keep small reminders on this device.'),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(
                    controller: noteController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Write a note...',
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => addNote(),
                  ),
                  const Divider(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: addNote,
                      icon: const Icon(Icons.add),
                      label: const Text('Save note'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (notes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 36),
              child: Column(
                children: [
                  Icon(
                    Icons.note_add_outlined,
                    size: 44,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No notes yet',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Your saved notes will appear here.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          else
            ...List.generate(
              notes.length,
              (index) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.notes),
                  ),
                  title: Text(notes[index]),
                  trailing: IconButton(
                    tooltip: 'Delete note',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => deleteNote(index),
                  ),
                ),
              ),
            ),
        ],
      );

  Widget counterPage() => Center(
        key: const ValueKey('counter'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.touch_app, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Tap Counter',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap the button and watch the number grow.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(
                  scale: animation,
                  child: child,
                ),
                child: Text(
                  '$taps',
                  key: ValueKey(taps),
                  style: const TextStyle(
                    fontSize: 78,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: 190,
                height: 56,
                child: FilledButton.icon(
                  onPressed: increment,
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Tap me',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: reset,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset counter'),
              ),
            ],
          ),
        ),
      );

  Widget statCard(
    String label,
    String value,
    IconData icon,
  ) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(height: 14),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );

  Widget toolTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) =>
      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(child: Icon(icon)),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
