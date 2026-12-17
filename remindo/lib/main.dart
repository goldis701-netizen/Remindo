import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'firebase_options.dart';
import 'notification_platform_stub.dart'
    if (dart.library.html) 'notification_platform_web.dart'
    as browser_notifications;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint('Notification init error: $e');
  }

  runApp(const RemindoApp());
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleSignInInitialization;

  Future<User?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'});

        final userCredential = await _auth.signInWithPopup(googleProvider);
        return userCredential.user;
      }

      _googleSignInInitialization ??= _googleSignIn.initialize();
      await _googleSignInInitialization;

      final googleAccount = await _googleSignIn.authenticate();
      final googleAuth = googleAccount.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const windows = WindowsInitializationSettings(
      appName: 'Remindo',
      appUserModelId: 'com.example.remindo',
      guid: 'd49b0314-ee7a-4aa4-bf79-97cdb8a991bb',
    );

    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
      windows: windows,
    );

    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {},
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'remindo_channel',
      'Reminders',
      description: 'Task reminder notifications',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    tz.initializeTimeZones();

    try {
      final currentTimeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(currentTimeZone.identifier));
    } catch (e) {
      debugPrint('Timezone error: $e');
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) {
      return browser_notifications.requestNotificationPermission();
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return false;

      final notificationsAllowed =
          await android.requestNotificationsPermission() ?? false;
      if (!notificationsAllowed) return false;

      final exactAlarmsAllowed =
          await android.canScheduleExactNotifications() ?? false;
      if (!exactAlarmsAllowed) {
        await android.requestExactAlarmsPermission();
      }
      return true;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        return await _notifications
                .resolvePlatformSpecificImplementation<
                  MacOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;
      }

      return await _notifications
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
    }

    return true;
  }

  Future<void> showAlert(String title, String body) async {
    if (kIsWeb) {
      final granted = await browser_notifications
          .requestNotificationPermission();
      if (granted) {
        await browser_notifications.scheduleBrowserNotification(
          id: DateTime.now().millisecondsSinceEpoch,
          title: title,
          body: body,
          scheduledAt: DateTime.now(),
        );
      }
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'remindo_channel',
        'Reminders',
        channelDescription: 'Task reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  Future<bool> scheduleNotification(Task task) async {
    if (task.reminder == null || task.reminder!.isBefore(DateTime.now())) {
      return false;
    }

    final body = task.description.isEmpty ? task.category : task.description;

    if (kIsWeb) {
      if (!await browser_notifications.notificationPermissionGranted) {
        return false;
      }
      await browser_notifications.scheduleBrowserNotification(
        id: task.id.hashCode,
        title: task.title,
        body: body,
        scheduledAt: task.reminder!,
      );
      return true;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'remindo_channel',
        'Reminders',
        channelDescription: 'Task reminder notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    var androidScheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final canScheduleExact =
          await _notifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.canScheduleExactNotifications() ??
          false;
      if (!canScheduleExact) {
        androidScheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
      }
    }

    await _notifications.zonedSchedule(
      id: task.id.hashCode,
      title: task.title,
      body: body,
      scheduledDate: tz.TZDateTime.from(task.reminder!, tz.local),
      notificationDetails: details,
      androidScheduleMode: androidScheduleMode,
    );
    return true;
  }

  Future<void> cancelNotification(String taskId) async {
    if (kIsWeb) {
      await browser_notifications.cancelBrowserNotification(taskId.hashCode);
      return;
    }
    await _notifications.cancel(id: taskId.hashCode);
  }
}

class AppColors {
  static const primary = Color(0xFF583101);
  static const secondary = Color(0xFF9C6644);
  static const background = Color(0xFFD7A86E);
  static const cardLight = Color(0xFFE6CCB2);
  static const darkBg = Color(0xFF1D1A18);
  static const darkCard = Color(0xFF2A2523);
  static const darkText = Colors.white;
  static const lightText = Colors.black87;

  static Color darkTextColor(Brightness brightness) =>
      brightness == Brightness.dark ? Colors.white : Colors.black87;
}

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String photoUrl;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoUrl,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get displayLabel {
    final cleaned = displayName.trim();
    if (cleaned.isNotEmpty) return cleaned;

    final base = email.trim();
    if (base.isEmpty) return 'User';

    final name = base.split('@').first;
    return name.isEmpty ? 'User' : name;
  }

  String get initials {
    final label = displayLabel.trim();
    if (label.isEmpty) return 'U';
    final parts = label.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    uid: json['uid'] ?? '',
    email: json['email'] ?? '',
    displayName: json['displayName'] ?? '',
    photoUrl: json['photoUrl'] ?? '',
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );

  factory AppUser.fromFirebaseUser(User user) {
    final fallbackEmail = user.providerData.isNotEmpty
        ? (user.providerData.first.email ?? '')
        : '';

    return AppUser(
      uid: user.uid,
      email: user.email ?? fallbackEmail,
      displayName: user.displayName ?? '',
      photoUrl: user.photoURL ?? '',
    );
  }
}

class UserProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection('user_profiles');

  Future<AppUser?> load(String uid) async {
    try {
      final snapshot = await _profiles.doc(uid).get();
      if (!snapshot.exists || snapshot.data() == null) return null;
      return AppUser.fromJson(snapshot.data()!);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(AppUser user) async {
    try {
      await _profiles.doc(user.uid).set(user.toJson());
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_${user.uid}', jsonEncode(user.toJson()));
    }
  }
}

class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> tasksForUser(String uid) =>
      _firestore.collection('users').doc(uid).collection('tasks');

  Future<List<Task>> loadTasks(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final localData = prefs.getStringList('tasks_$uid') ?? [];

    try {
      final snapshot = await tasksForUser(uid).get();
      if (snapshot.docs.isNotEmpty) {
        final tasks = snapshot.docs
            .map((doc) => Task.fromJson({...doc.data(), 'id': doc.id}))
            .toList();
        await prefs.setStringList(
          'tasks_$uid',
          tasks.map((task) => jsonEncode(task.toJson())).toList(),
        );
        return tasks;
      }
    } catch (_) {
      // Fall back to local persistence when Firestore is unavailable.
    }

    return localData
        .map((taskJson) => Task.fromJson(jsonDecode(taskJson)))
        .toList();
  }

  Future<void> saveTasks(String uid, List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'tasks_$uid',
      tasks.map((task) => jsonEncode(task.toJson())).toList(),
    );

    try {
      final batch = _firestore.batch();
      final collection = tasksForUser(uid);
      final existing = await collection.get();

      for (final doc in existing.docs) {
        batch.delete(doc.reference);
      }

      for (final task in tasks) {
        batch.set(collection.doc(task.id), task.toJson());
      }

      await batch.commit();
    } catch (_) {
      // Local storage is still kept as the fallback.
    }
  }
}

enum TaskPriority { low, medium, high }

extension TaskPriorityLabel on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}

class Task {
  String id;
  String title;
  String description;
  DateTime? reminder;
  String category;
  TaskPriority priority;
  bool isDone;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.reminder,
    required this.category,
    required this.priority,
    this.isDone = false,
    required this.createdAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? reminder,
    String? category,
    TaskPriority? priority,
    bool? isDone,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reminder: reminder ?? this.reminder,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'reminder': reminder?.toIso8601String(),
    'category': category,
    'priority': priority.name,
    'isDone': isDone,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    reminder: json['reminder'] != null
        ? DateTime.parse(json['reminder'])
        : null,
    category: json['category'] ?? 'General',
    priority: TaskPriority.values.firstWhere(
      (e) => e.name == json['priority'],
      orElse: () => TaskPriority.medium,
    ),
    isDone: json['isDone'] ?? false,
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );
}

class TaskActionResult {
  final Task? task;
  final bool deleted;

  const TaskActionResult({this.task, this.deleted = false});
}

class RemindoApp extends StatefulWidget {
  const RemindoApp({super.key});

  @override
  State<RemindoApp> createState() => _RemindoAppState();
}

class _RemindoAppState extends State<RemindoApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Remindo',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.secondary,
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardLight,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: const TextStyle(color: AppColors.lightText),
          hintStyle: const TextStyle(color: Colors.black54),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF171412),
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: AppColors.darkCard,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.darkBg,
          onSurface: Colors.white,
        ),
        textTheme: ThemeData(
          brightness: Brightness.dark,
        ).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkCard,
          labelStyle: const TextStyle(color: Colors.white70),
          hintStyle: const TextStyle(color: Colors.white60),
          prefixIconColor: Colors.white70,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.secondary),
          ),
        ),
      ),
      home: AuthGate(toggleTheme: toggleTheme),
    );
  }
}

class AuthGate extends StatelessWidget {
  final VoidCallback toggleTheme;

  const AuthGate({super.key, required this.toggleTheme});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return LoginScreen(toggleTheme: toggleTheme);
        }

        return HomeScreen(
          key: ValueKey(user.uid),
          user: user,
          toggleTheme: toggleTheme,
        );
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const LoginScreen({super.key, required this.toggleTheme});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final pass = TextEditingController();
  final confirmPass = TextEditingController();
  bool _isCreatingAccount = false;
  bool _isBusy = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  void _showAuthError(Object error) {
    final message = switch (error) {
      FirebaseAuthException(code: 'email-already-in-use') =>
        'An account already exists for this email. Sign in instead.',
      FirebaseAuthException(code: 'invalid-email') =>
        'Enter a valid email address.',
      FirebaseAuthException(code: 'weak-password') =>
        'Use a password with at least 6 characters.',
      FirebaseAuthException(code: 'user-not-found') =>
        'No account exists for this email. Create an account first.',
      FirebaseAuthException(code: 'wrong-password' || 'invalid-credential') =>
        'The email or password is incorrect.',
      FirebaseAuthException(code: 'operation-not-allowed') =>
        'Email/password sign-in is not enabled in Firebase Console.',
      FirebaseAuthException(code: 'network-request-failed') =>
        'Network error. Check your connection and try again.',
      _ => 'Authentication failed: $error',
    };

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitEmailPassword() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => _isBusy = true);

    try {
      if (_isCreatingAccount) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: pass.text,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: pass.text,
        );
      }
    } catch (error) {
      if (mounted) _showAuthError(error);
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isBusy = true);

    try {
      await AuthService().signInWithGoogle();
    } catch (e) {
      if (mounted) _showAuthError(e);
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    confirmPass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.alarm,
                      size: 80,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Remindo',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: pass,
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                    ),
                    if (_isCreatingAccount) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: confirmPass,
                        obscureText: _obscureConfirmPassword,
                        validator: (value) {
                          if (_isCreatingAccount && value != pass.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: _obscureConfirmPassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () => setState(
                              () => _obscureConfirmPassword =
                                  !_obscureConfirmPassword,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isBusy ? null : _submitEmailPassword,
                        child: Text(
                          _isBusy
                              ? 'Please wait...'
                              : _isCreatingAccount
                              ? 'Create account'
                              : 'Log in',
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _isBusy
                          ? null
                          : () => setState(() {
                              _isCreatingAccount = !_isCreatingAccount;
                              confirmPass.clear();
                            }),
                      child: Text(
                        _isCreatingAccount
                            ? 'Already have an account? Log in'
                            : 'New here? Create an account',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isBusy ? null : _signInWithGoogle,
                        icon: const Icon(Icons.g_mobiledata_rounded),
                        label: const Text('Continue with Google'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum TaskSortMode { newest, dueSoonest, priorityHighToLow }

extension TaskSortModeLabel on TaskSortMode {
  String get label {
    switch (this) {
      case TaskSortMode.newest:
        return 'Newest';
      case TaskSortMode.dueSoonest:
        return 'Due soonest';
      case TaskSortMode.priorityHighToLow:
        return 'Priority';
    }
  }
}

class HomeScreen extends StatefulWidget {
  final User user;
  final VoidCallback toggleTheme;

  const HomeScreen({super.key, required this.user, required this.toggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskRepository _taskRepository = TaskRepository();
  final UserProfileRepository _profileRepository = UserProfileRepository();

  List<Task> tasks = [];
  AppUser profile = AppUser(uid: '', email: '', displayName: '', photoUrl: '');

  String searchQuery = '';
  String selectedCategory = 'All';
  TaskPriority? selectedPriority;
  TaskSortMode sortMode = TaskSortMode.newest;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadTasks();
  }

  Future<void> _loadProfile() async {
    final savedProfile = await _profileRepository.load(widget.user.uid);
    final currentProfile =
        savedProfile ?? AppUser.fromFirebaseUser(widget.user);

    if (!mounted) return;

    setState(() {
      profile = currentProfile;
    });

    await _profileRepository.save(currentProfile);
  }

  Future<void> _loadTasks() async {
    final loadedTasks = await _taskRepository.loadTasks(widget.user.uid);
    if (!mounted) return;

    setState(() {
      tasks = loadedTasks;
    });

    for (final task in loadedTasks.where((task) => !task.isDone)) {
      await NotificationService().scheduleNotification(task);
    }
  }

  Future<void> saveTasks() async {
    await _taskRepository.saveTasks(widget.user.uid, tasks);
  }

  Future<void> addTask(Task task) async {
    setState(() => tasks.add(task));
    await saveTasks();
    final scheduled = await NotificationService().scheduleNotification(task);

    if (task.reminder != null && mounted) {
      final timeLeft = task.reminder!.difference(DateTime.now());
      if (!timeLeft.isNegative) {
        final message = scheduled
            ? 'Reminder set for ${formatReminder(task.reminder)}'
            : 'Task saved. Enable notifications from the bell icon to receive this reminder.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> toggleDone(int index) async {
    setState(() {
      tasks[index].isDone = !tasks[index].isDone;
    });
    await saveTasks();

    if (tasks[index].isDone) {
      await NotificationService().cancelNotification(tasks[index].id);
    } else {
      await NotificationService().scheduleNotification(tasks[index]);
    }
  }

  Future<void> _enableNotifications() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final enabled = await NotificationService().requestPermission();
    if (!mounted) return;

    if (enabled) {
      for (final task in tasks.where((task) => !task.isDone)) {
        await NotificationService().scheduleNotification(task);
      }
    }

    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          enabled
              ? 'Notifications enabled'
              : 'Notifications are blocked or unsupported. Allow them in your browser or device settings.',
        ),
      ),
    );
  }

  Future<void> editTask(int index) async {
    final updatedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => AddTaskScreen(task: tasks[index])),
    );

    if (updatedTask == null || !mounted) return;

    final oldTask = tasks[index];
    if (oldTask.reminder != null) {
      await NotificationService().cancelNotification(oldTask.id);
    }

    setState(() {
      tasks[index] = updatedTask;
    });

    await saveTasks();
    if (updatedTask.reminder != null && !updatedTask.isDone) {
      await NotificationService().scheduleNotification(updatedTask);
    }
  }

  Future<void> openTaskDetail(Task task) async {
    final result = await Navigator.push<TaskActionResult>(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );

    if (!mounted || result == null) return;

    if (result.deleted) {
      final index = tasks.indexWhere((element) => element.id == task.id);
      if (index >= 0) {
        await deleteTask(index);
      }
      return;
    }

    if (result.task == null) return;

    final index = tasks.indexWhere((element) => element.id == result.task!.id);
    if (index >= 0) {
      setState(() {
        tasks[index] = result.task!;
      });
      await saveTasks();
      if (result.task!.reminder != null && !result.task!.isDone) {
        await NotificationService().scheduleNotification(result.task!);
      }
    }
  }

  Future<void> deleteTask(int index) async {
    await NotificationService().cancelNotification(tasks[index].id);
    setState(() {
      tasks.removeAt(index);
    });
    await saveTasks();
  }

  Future<void> _openProfile() async {
    final updatedProfile = await Navigator.push<AppUser>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(user: widget.user, profile: profile),
      ),
    );

    if (updatedProfile == null || !mounted) return;

    setState(() {
      profile = updatedProfile;
    });
    await _profileRepository.save(updatedProfile);
  }

  List<String> get categories {
    final values = <String>{'All', 'Work', 'Study', 'Personal', 'General'};
    values.addAll(tasks.map((e) => e.category));
    return values.toList();
  }

  Color getPriorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
    }
  }

  String formatReminder(DateTime? reminder) {
    if (reminder == null) return 'No reminder';
    return '${reminder.day}/${reminder.month}/${reminder.year} '
        '${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}';
  }

  List<Task> get sortedTasks {
    final visible = tasks.where((task) {
      final matchesSearch =
          task.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(searchQuery.toLowerCase()) ||
          task.category.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesCategory =
          selectedCategory == 'All' || task.category == selectedCategory;

      final matchesPriority =
          selectedPriority == null || task.priority == selectedPriority;

      return matchesSearch && matchesCategory && matchesPriority;
    }).toList();

    switch (sortMode) {
      case TaskSortMode.newest:
        visible.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case TaskSortMode.dueSoonest:
        visible.sort((a, b) {
          final aTime = a.reminder ?? DateTime(2100);
          final bTime = b.reminder ?? DateTime(2100);
          return aTime.compareTo(bTime);
        });
        break;
      case TaskSortMode.priorityHighToLow:
        visible.sort((a, b) {
          final priorityOrder = {
            TaskPriority.high: 3,
            TaskPriority.medium: 2,
            TaskPriority.low: 1,
          };
          final diff =
              (priorityOrder[b.priority] ?? 0) -
              (priorityOrder[a.priority] ?? 0);
          if (diff != 0) return diff;
          return b.createdAt.compareTo(a.createdAt);
        });
        break;
    }

    return visible;
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = sortedTasks;
    final completedCount = tasks.where((e) => e.isDone).length;
    final pendingCount = tasks.length - completedCount;
    final textColor = AppColors.darkTextColor(Theme.of(context).brightness);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.secondary,
              backgroundImage:
                  (profile.photoUrl.trim().isNotEmpty &&
                      Uri.tryParse(profile.photoUrl) != null)
                  ? NetworkImage(profile.photoUrl.trim())
                  : null,
              child:
                  (profile.photoUrl.trim().isEmpty ||
                      Uri.tryParse(profile.photoUrl) == null)
                  ? Text(
                      profile.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                profile.displayLabel,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Enable notifications',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: _enableNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: _openProfile,
          ),
          IconButton(
            icon: const Icon(Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: AuthService().signOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final task = await Navigator.push<Task>(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
          if (task != null) {
            await addTask(task);
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => searchQuery = value);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: categories
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) {
                      setState(() => selectedCategory = value!);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<TaskPriority?>(
                    initialValue: selectedPriority,
                    decoration: const InputDecoration(
                      labelText: 'Priority',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<TaskPriority?>(
                        value: null,
                        child: Text('All'),
                      ),
                      ...TaskPriority.values.map(
                        (e) => DropdownMenuItem<TaskPriority?>(
                          value: e,
                          child: Text(e.label),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => selectedPriority = value);
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonFormField<TaskSortMode>(
              initialValue: sortMode,
              decoration: const InputDecoration(
                labelText: 'Sort by',
                border: OutlineInputBorder(),
              ),
              items: TaskSortMode.values
                  .map(
                    (mode) =>
                        DropdownMenuItem(value: mode, child: Text(mode.label)),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => sortMode = value ?? sortMode),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('Total', style: TextStyle(color: textColor)),
                          const SizedBox(height: 6),
                          Text(
                            '${tasks.length}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('Completed', style: TextStyle(color: textColor)),
                          const SizedBox(height: 6),
                          Text(
                            '$completedCount',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('Pending', style: TextStyle(color: textColor)),
                          const SizedBox(height: 6),
                          Text(
                            '$pendingCount',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredTasks.isEmpty
                ? Center(
                    child: Text(
                      'No tasks found',
                      style: TextStyle(fontSize: 18, color: textColor),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.of(context).size.width > 700
                          ? 4
                          : 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.60,
                    ),
                    itemCount: filteredTasks.length,
                    itemBuilder: (_, i) {
                      final task = filteredTasks[i];
                      final originalIndex = tasks.indexWhere(
                        (element) => element.id == task.id,
                      );

                      return InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => openTaskDetail(task),
                        child: Card(
                          elevation: 4,
                          color: getPriorityColor(
                            task.priority,
                          ).withValues(alpha: 0.08),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                      value: task.isDone,
                                      onChanged: (_) =>
                                          toggleDone(originalIndex),
                                    ),
                                    Expanded(
                                      child: Text(
                                        task.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          decoration: task.isDone
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: getPriorityColor(
                                      task.priority,
                                    ).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    task.priority.label,
                                    style: TextStyle(
                                      color: getPriorityColor(task.priority),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '?? ${task.category}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  task.description.isEmpty
                                      ? 'No description'
                                      : task.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '? ${formatReminder(task.reminder)}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: textColor,
                                  ),
                                ),
                                const Spacer(),
                                Row(
                                  children: [
                                    Icon(
                                      task.isDone
                                          ? Icons.check_circle
                                          : Icons.pending,
                                      color: task.isDone
                                          ? Colors.green
                                          : Colors.orange,
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      tooltip: 'Edit task',
                                      onPressed: () => editTask(originalIndex),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          deleteTask(originalIndex),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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

class ProfileScreen extends StatefulWidget {
  final User user;
  final AppUser profile;

  const ProfileScreen({super.key, required this.user, required this.profile});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _displayNameController;
  late final TextEditingController _photoUrlController;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(
      text: widget.profile.displayName,
    );
    _photoUrlController = TextEditingController(text: widget.profile.photoUrl);
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _photoUrlController.text.trim();
    final hasImage = imageUrl.isNotEmpty && Uri.tryParse(imageUrl) != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: AppColors.secondary,
              backgroundImage: hasImage ? NetworkImage(imageUrl) : null,
              child: hasImage
                  ? null
                  : Text(
                      widget.profile.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _displayNameController,
              decoration: const InputDecoration(
                labelText: 'Display name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _photoUrlController,
              decoration: const InputDecoration(
                labelText: 'Profile picture URL',
                border: OutlineInputBorder(),
                hintText: 'https://example.com/avatar.png',
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Visible as: ${_displayNameController.text.trim().isNotEmpty ? _displayNameController.text.trim() : widget.profile.displayLabel}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final updated = AppUser(
                    uid: widget.user.uid,
                    email: widget.user.email ?? widget.profile.email,
                    displayName: _displayNameController.text.trim(),
                    photoUrl: _photoUrlController.text.trim(),
                    createdAt: widget.profile.createdAt,
                  );
                  Navigator.pop(context, updated);
                },
                child: const Text('Save profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskDetailScreen extends StatefulWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  Future<void> _toggleDone() async {
    final updatedTask = _task.copyWith(isDone: !_task.isDone);
    setState(() => _task = updatedTask);
    if (!mounted) return;
    Navigator.pop(context, TaskActionResult(task: updatedTask));
  }

  Future<void> _editTask() async {
    final updatedTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => AddTaskScreen(task: _task)),
    );

    if (updatedTask == null || !mounted) return;

    setState(() => _task = updatedTask);
    Navigator.pop(context, TaskActionResult(task: updatedTask));
  }

  Future<void> _deleteTask() async {
    Navigator.pop(context, const TaskActionResult(deleted: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _editTask),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _deleteTask,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _task.title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blueGrey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.flag,
                    size: 16,
                    color: switch (_task.priority) {
                      TaskPriority.high => Colors.red,
                      TaskPriority.medium => Colors.orange,
                      TaskPriority.low => Colors.green,
                    },
                  ),
                  const SizedBox(width: 6),
                  Text(_task.priority.label),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _infoRow('Category', _task.category),
            _infoRow(
              'Reminder',
              _task.reminder == null
                  ? 'No reminder'
                  : '${_task.reminder!.day}/${_task.reminder!.month}/${_task.reminder!.year} ${_task.reminder!.hour.toString().padLeft(2, '0')}:${_task.reminder!.minute.toString().padLeft(2, '0')}',
            ),
            _infoRow(
              'Created',
              '${_task.createdAt.day}/${_task.createdAt.month}/${_task.createdAt.year} ${_task.createdAt.hour.toString().padLeft(2, '0')}:${_task.createdAt.minute.toString().padLeft(2, '0')}',
            ),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _task.description.isEmpty
                  ? 'No description provided.'
                  : _task.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _toggleDone,
                icon: Icon(_task.isDone ? Icons.undo : Icons.check_circle),
                label: Text(_task.isDone ? 'Mark as not done' : 'Mark as done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final title = TextEditingController();
  final description = TextEditingController();

  DateTime? selectedTime;
  String category = 'General';
  TaskPriority priority = TaskPriority.medium;

  @override
  void initState() {
    super.initState();

    final existingTask = widget.task;
    if (existingTask != null) {
      title.text = existingTask.title;
      description.text = existingTask.description;
      selectedTime = existingTask.reminder;
      category = existingTask.category;
      priority = existingTask.priority;
    }
  }

  Future<void> pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) return;

    setState(() {
      selectedTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void save() {
    if (title.text.trim().isEmpty) return;

    Navigator.pop(
      context,
      Task(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.text.trim(),
        description: description.text.trim(),
        reminder: selectedTime,
        category: category,
        priority: priority,
        isDone: widget.task?.isDone ?? false,
        createdAt: widget.task?.createdAt ?? DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reminderText = selectedTime == null
        ? 'No reminder selected'
        : '${selectedTime!.day}/${selectedTime!.month}/${selectedTime!.year} '
              '${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}';

    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Task' : 'Add Task')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: 'Task',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: description,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                'Work',
                'Study',
                'Personal',
                'General',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => category = val ?? category),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TaskPriority>(
              initialValue: priority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
              items: TaskPriority.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (val) => setState(() => priority = val ?? priority),
            ),
            const SizedBox(height: 16),
            ListTile(
              tileColor: Colors.grey.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: const Icon(Icons.access_alarm),
              title: const Text('Reminder'),
              subtitle: Text(reminderText),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: pickDateTime,
                child: const Text('Set Reminder'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: save,
                child: Text(isEditing ? 'Update Task' : 'Save Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
