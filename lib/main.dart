import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String supabasePublishableKey =
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

String? startupError;

const Color purple = Color(0xFF9B72FF);

const Color background = Color(0xFF101014);
const Color cardColor = Color(0xFF1D1D25);
const Color muted = Color(0xFFAAAAAA);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      throw Exception('Supabase configuration is missing.');
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabasePublishableKey,
    );

    final client = Supabase.instance.client;

    if (client.auth.currentSession == null) {
      await client.auth.signInAnonymously();
    }
  } catch (error) {
    startupError = error.toString();
  }

  runApp(const TogetherApp());
}

class TogetherApp extends StatelessWidget {
  const TogetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TOGETHER',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    timer = Timer(const Duration(milliseconds: 2300), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomePage()),
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: 0.9,
            colors: [Color(0xFF29203D), background],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: controller,
              curve: Curves.easeIn,
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.7, end: 1).animate(
                CurvedAnimation(
                  parent: controller,
                  curve: Curves.easeOutBack,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'together_splash.png',
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'TOGETHER',
                    style: TextStyle(
                      fontSize: 31,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 5,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Different places. One experience.',
                    style: TextStyle(color: muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const RoomsScreen(),
      const MessagesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardColor,
        indicatorColor: purple.withAlpha(45),
        selectedIndex: selectedIndex,
        onDestinationSelected: (value) {
          setState(() => selectedIndex = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon: Icon(Icons.video_library_rounded),
            label: 'Rooms',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void openRoom(BuildContext context, bool create) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoomSetupPage(isCreating: create),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'TOGETHER',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            IconButton(
              onPressed: () => showMessage(context, 'No new notifications.'),
              icon: const Icon(Icons.notifications_none_rounded),
              style: IconButton.styleFrom(backgroundColor: cardColor),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Text(
          'Different places.',
          style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold),
        ),
        const Text(
          'One experience.',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.bold,
            color: purple,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Watch movies and shows together, wherever you are.',
          style: TextStyle(color: muted, height: 1.5),
        ),
        const SizedBox(height: 28),
        ActionCard(
          icon: Icons.add_circle_outline_rounded,
          title: 'Create a room',
          subtitle: 'Start a watch party with your friends',
          action: 'Create room',
          onTap: () => openRoom(context, true),
        ),
        const SizedBox(height: 15),
        ActionCard(
          icon: Icons.login_rounded,
          title: 'Join a room',
          subtitle: 'Enter a room code and watch together',
          action: 'Join room',
          onTap: () => openRoom(context, false),
        ),
        const SizedBox(height: 30),
        const Text(
          'Your experience',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(
              child: FeatureCard(
                icon: Icons.sync_rounded,
                title: 'Sync',
                subtitle: 'Watch together',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: FeatureCard(
                icon: Icons.chat_rounded,
                title: 'Chat',
                subtitle: 'Stay connected',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: FeatureCard(
                icon: Icons.lock_outline_rounded,
                title: 'Private',
                subtitle: 'Your own rooms',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: FeatureCard(
                icon: Icons.people_outline_rounded,
                title: 'Together',
                subtitle: 'With friends',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: purple.withAlpha(65)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: purple, size: 32),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(color: muted)),
              const SizedBox(height: 17),
              Row(
                children: [
                  Text(
                    action,
                    style: const TextStyle(
                      color: purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: purple,
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: purple, size: 25),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class RoomSetupPage extends StatefulWidget {
  final bool isCreating;

  const RoomSetupPage({super.key, required this.isCreating});

  @override
  State<RoomSetupPage> createState() => _RoomSetupPageState();
}

class _RoomSetupPageState extends State<RoomSetupPage> {
  final nameController = TextEditingController();
  final codeController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    super.dispose();
  }

  String generateCode() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(
      6,
      (_) => characters[random.nextInt(characters.length)],
    ).join();
  }

  Future<void> continueToRoom() async {
  final roomName = nameController.text.trim();
  final roomCode = codeController.text.trim().toUpperCase();

  if (widget.isCreating && roomName.isEmpty) {
    showMessage(context, 'Please enter a room name.');
    return;
  }

  if (!widget.isCreating && roomCode.length < 4) {
    showMessage(context, 'Please enter a valid room code.');
    return;
  }

  try {
    final client = Supabase.instance.client;

    // Ensure that the user is authenticated.
    if (client.auth.currentUser == null) {
      await client.auth.signInAnonymously();
    }

    if (client.auth.currentUser == null) {
      throw Exception('Anonymous sign-in failed. Please try again.');
    }

    final response = widget.isCreating
        ? await client.rpc(
            'create_room',
            params: {'p_room_name': roomName},
          )
        : await client.rpc(
            'join_room',
            params: {'p_room_code': roomCode},
          );

    dynamic room = response;

    if (room is List && room.isNotEmpty) {
      room = room.first;
    }

    if (room is! Map) {
      throw Exception('Unexpected room information received.');
    }

    final actualRoomId = room['room_id']?.toString() ?? '';
final actualRoomCode = room['room_code']?.toString() ?? '';
final actualRoomName =
    room['room_name']?.toString() ?? 'Joined room';

if (actualRoomId.isEmpty) {
  throw Exception('Room ID was not returned by the server.');
}

    if (actualRoomCode.isEmpty) {
      throw Exception('Room code was not returned by the server.');
    }

    if (!mounted) return;
  
 Navigator.of(context).push(
     MaterialPageRoute<void>(
         builder: (_) => DemoRoomPage(
             roomId: actualRoomId,
             roomName: actualRoomName,
             roomCode: actualRoomCode,
             isHost: widget.isCreating,
         ),
      ),
    );
  } catch (error) {
    if (!mounted) return;
    showMessage(context, 'Unable to access room: $error');
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isCreating ? 'Create room' : 'Join room')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Icon(
            widget.isCreating
                ? Icons.video_call_rounded
                : Icons.meeting_room_rounded,
            color: purple,
            size: 58,
          ),
          const SizedBox(height: 18),
          Text(
            widget.isCreating ? 'Set up your watch party' : 'Join your friends',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Room creation and joining are currently a visual prototype. '
            'A shared server is needed to connect different devices.',
            style: TextStyle(color: muted, height: 1.5),
          ),
          const SizedBox(height: 28),
          if (widget.isCreating) ...[
            const Text('Room name'),
            const SizedBox(height: 9),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Friday movie night',
                prefixIcon: Icon(Icons.movie_outlined),
              ),
            ),
          ] else ...[
            const Text('Room code'),
            const SizedBox(height: 9),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 8,
              decoration: const InputDecoration(
                hintText: 'ENTER CODE',
                prefixIcon: Icon(Icons.key_rounded),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 17),
            ),
            onPressed: continueToRoom,
            child: Text(widget.isCreating ? 'Create room' : 'Join room'),
          ),
        ],
      ),
    );
  }
}

class DemoRoomPage extends StatelessWidget {
  final String roomName;
  final String roomCode;
  final bool isHost;

  const DemoRoomPage({
    super.key,
    required this.roomName,
    required this.roomCode,
    required this.isHost,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Watch room')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: purple.withAlpha(65)),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_circle_outline, color: purple, size: 62),
                SizedBox(height: 10),
                Text('Video player coming soon'),
                SizedBox(height: 5),
                Text(
                  'Playback is not connected yet',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            roomName,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Share this code with your friends:'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  roomCode,
                  style: const TextStyle(
                    fontSize: 23,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                    color: purple,
                  ),
                ),
                IconButton(
                  onPressed: () => showMessage(
                    context,
                    'Copying room codes will be added with sharing support.',
                  ),
                  icon: const Icon(Icons.copy_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ListTile(
            tileColor: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: const Icon(Icons.person, color: purple),
            title: const Text('You'),
            subtitle: Text(isHost ? 'Host' : 'Guest preview'),
          ),
          const SizedBox(height: 18),
          const Text(
            'This is a preview room. Other people cannot connect yet, '
            'and playback and chat are not active.',
            style: TextStyle(color: muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyPage(
      icon: Icons.video_library_outlined,
      title: 'Your rooms',
      message: 'Your watch rooms will appear here.',
    );
  }
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyPage(
      icon: Icons.chat_bubble_outline_rounded,
      title: 'Messages',
      message: 'Your conversations will appear here.',
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final usernameController = TextEditingController();
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user != null) {
        final profile = await client
            .from('profiles')
            .select('username')
            .eq('user_id', user.id)
            .maybeSingle();

        if (profile != null) {
          usernameController.text = profile['username'] ?? '';
        }
      }
    } catch (error) {
      if (mounted) {
        showMessage(context, 'Unable to load profile: $error');
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> saveProfile() async {
    final name = usernameController.text.trim();

    if (name.isEmpty) {
      showMessage(context, 'Please enter a username.');
      return;
    }

    if (name.length < 3) {
      showMessage(context, 'Username must have at least 3 characters.');
      return;
    }

    setState(() => isSaving = true);

    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user == null) {
        throw Exception('User authentication required.');
      }

      await client.from('profiles').upsert({
        'user_id': user.id,
        'username': name,
      }, onConflict: 'user_id');

      if (mounted) {
        showMessage(context, 'Your username has been saved!');
      }
    } catch (error) {
      if (mounted) {
        showMessage(context, 'Unable to save username: $error');
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 20),
        const Text(
          'Your profile',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          'Set a username to help friends recognise you.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 25),
        const Text('Username'),
        const SizedBox(height: 9),
        TextField(
          controller: usernameController,
          enabled: !isLoading && !isSaving,
          maxLength: 20,
          decoration: const InputDecoration(
            hintText: 'Enter your username',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          onPressed: isLoading || isSaving ? null : saveProfile,
          child: Text(
            isLoading
                ? 'Loading...'
                : isSaving
                    ? 'Saving...'
                    : 'Save profile',
          ),
        ),
      ],
    );
  }
}
class EmptyPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmptyPage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: purple, size: 55),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
