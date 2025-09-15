import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'Pages/SplashScreen.dart';
import 'Pages/Signup.dart';


import 'firebase_options.dart';

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if not yet initialized
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  print("Background message received: ${message.notification?.title}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DoctorX App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _firebaseReady = false;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();

    // Splash screen delay (safe)
    Future.delayed(const Duration(seconds: 2), () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _showSplash = false);
      });
    });

    _initFirebaseServices();
  }

  Future<void> _initFirebaseServices() async {
    try {
      // -------------------------------
      // App Check (Debug / Release)
      // -------------------------------
      bool isDebug = false;
      assert(() {
        isDebug = true;
        return true;
      }());

      await FirebaseAppCheck.instance.activate(
        androidProvider:
        isDebug ? AndroidProvider.debug : AndroidProvider.playIntegrity,
      );

      // -------------------------------
      // Firebase Messaging
      // -------------------------------
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      String? token = await messaging.getToken();
      print("FCM Token: $token");

      FirebaseMessaging.onMessage.listen((message) {
        print("Foreground message: ${message.notification?.title}");
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        print("Notification opened: ${message.notification?.title}");
      });

      // Mark Firebase ready (safe)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _firebaseReady = true);
      });
    } catch (e) {
      print("Firebase init error: $e");
    }
  }

  Future<void> _updateFcmToken(User user) async {
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmToken': fcmToken,
        'email': user.email,
      }, SetOptions(merge: true));
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmToken': newToken,
      }, SetOptions(merge: true));
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show splash if still active
    if (_showSplash) return SplashScreen();

    // Wait until Firebase setup finishes
    if (!_firebaseReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SplashScreen();
        }

        final user = snapshot.data;

        if (user != null) {
          _updateFcmToken(user);

          return FutureBuilder<DocumentSnapshot>(
            future:
            FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SplashScreen();
              }

              // if (snapshot.hasData && snapshot.data!.exists) {
              //   final userData = snapshot.data!.data() as Map<String, dynamic>;
              //   final isAdmin = userData['isAdmin'] == true;
              //   final isDelivery = userData['isDelivery'] == true;
              //
              //   // Wrap navigation in post-frame to avoid mouse_tracker assertion
              //   if (isAdmin || isDelivery) {
              //     return Builder(builder: (context) {
              //       WidgetsBinding.instance.addPostFrameCallback((_) {
              //         if (!mounted) return;
              //         Navigator.of(context).pushReplacement(MaterialPageRoute(
              //             builder: (_) => isAdmin
              //                 ? const AdminDashboardPage()
              //                 : const DeliveryBoyPanel()));
              //       });
              //       return const SizedBox.shrink(); // temporary placeholder
              //     });
              //   }
              //
              //   return SplashScreen();
              // }

              return SplashScreen();
            },
          );
        } else {
          return const SignupPage();
        }
      },
    );
  }
}
