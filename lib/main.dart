import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'This channel is used for important notifications.',
  importance: Importance.high,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: Platform.isAndroid
        ? const FirebaseOptions(
      apiKey: "AIzaSyA2AaHK2nZuyJITdLhVEp9c2lM3xScXSZI",
      appId: "1:164829344323:android:2b36234644b6c2cf0e5af6",
      messagingSenderId: "164829344323",
      projectId: "naser-next-media",
    )
        : const FirebaseOptions(
      apiKey: "AIzaSyCtBlfFK-3mLhMq0aqCaO1dK-2yBwxiwlw",
      appId: "1:164829344323:ios:49e561a9f1d693ae0e5af6",
      messagingSenderId: "164829344323",
      projectId: "naser-next-media",
      iosBundleId: "com.hamody.nextmedaino",
    ),
  );

  if (Platform.isAndroid) {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }
  if (message.notification == null) {
    await flutterLocalNotificationsPlugin.show(
      0,
      message.data['title'] ?? 'No Title',
      message.data['body'] ?? 'No Body',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription: 'This channel is used for important notifications.',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: Platform.isAndroid
        ? const FirebaseOptions(
      apiKey: "AIzaSyA2AaHK2nZuyJITdLhVEp9c2lM3xScXSZI",
      appId: "1:164829344323:android:2b36234644b6c2cf0e5af6",
      messagingSenderId: "164829344323",
      projectId: "naser-next-media",
    )
        : const FirebaseOptions(
      apiKey: "AIzaSyCtBlfFK-3mLhMq0aqCaO1dK-2yBwxiwlw",
      appId: "1:164829344323:ios:49e561a9f1d693ae0e5af6",
      messagingSenderId: "164829344323",
      projectId: "naser-next-media",
      iosBundleId: "com.hamody.nextmedaino",
    ),
  );

  final settings = await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  debugPrint(':bell: Permission status: ${settings.authorizationStatus}');

  if (Platform.isAndroid) {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}
Future<void> saveFcmTokenToServer() async {
  final prefs = await SharedPreferences.getInstance();
  final username = prefs.getString('username');
  if (username == null) return;

  final fcmToken = await FirebaseMessaging.instance.getToken();
  print("fcm222222");
  print(fcmToken);
  if (fcmToken == null) return;

  await http.post(
    Uri.parse('https://naser-next.com/app/naoggdgjk/save_fcm.php'),
    body: {
      'username': username,
      'fcm': fcmToken,
    },
  );
}


// ========================= App & Auth Flow =========================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),

        // ✨ كل ازرار ElevatedButton راح تطبق هذي الـ style
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            textStyle: const TextStyle(
              color: Colors.white,
              fontSize: 22,         // حجم الخط
              fontWeight: FontWeight.bold,
            ),
            backgroundColor: Colors.deepPurple, // اللون الأساسي
            foregroundColor: Colors.white,      // لون النص/الأيقونة
            minimumSize: const Size(double.infinity, 52), // عرض كامل وارتفاع ثابت
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),   // الحواف دائرية
            ),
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

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    final password = prefs.getString('password');

    if (username != null && password != null) {
      final res = await http.post(
        Uri.parse('https://naser-next.com/app/naoggdgjk/flutter.php'),
        body: {'username': username, 'password': password},
      );

      if (res.statusCode == 200 && res.body.trim() == 'success') {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Dashboard()),
        );
        return;
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    final u = _username.text.trim();
    final p = _password.text.trim();
    if (u.isEmpty || p.isEmpty) return;

    setState(() => _loading = true);

    final res = await http.post(
      Uri.parse('https://naser-next.com/app/naoggdgjk/flutter.php'),
      body: {'username': u, 'password': p},
    );

    setState(() => _loading = false);

    if (res.statusCode == 200 && res.body.trim() == 'success') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', u);
      await prefs.setString('password', p);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Dashboard()),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('اسم المستخدم أو كلمة المرور غير صحيحة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('تسجيل الدخول',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              _AppField(hint: 'اسم المستخدم', controller: _username),
              const SizedBox(height: 16),
              _AppField(hint: 'كلمة المرور', controller: _password, obscure: true),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : const Text('تسجيل الدخول', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                ),
                child: const Text('إنشاء حساب جديد'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _username = TextEditingController();
  final _fullname = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    if (_username.text.isEmpty ||
        _fullname.text.isEmpty ||
        _phone.text.isEmpty ||
        _password.text.isEmpty ||
        _confirm.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('يرجى ملء جميع الحقول')));
      return;
    }
    if (_password.text != _confirm.text) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('كلمتا المرور غير متطابقتين')));
      return;
    }

    setState(() => _loading = true);

    final res = await http.post(
      Uri.parse('https://naser-next.com/app/naoggdgjk/flutter_register.php'),
      body: {
        'username': _username.text.trim(),
        'fullname': _fullname.text.trim(),
        'phone': _phone.text.trim(),
        'password': _password.text.trim(),
        'confirm_password': _confirm.text.trim(),
      },
    );

    setState(() => _loading = false);

    if (res.statusCode == 200 && res.body.trim() == 'success') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', _username.text.trim());
      await prefs.setString('password', _password.text.trim());
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Dashboard()),
      );
    } else if (res.body.trim() == 'exists') {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('اسم المستخدم موجود مسبقاً')));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('فشل إنشاء الحساب')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text('إنشاء حساب جديد',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              _AppField(hint: 'اسم المستخدم', controller: _username),
              const SizedBox(height: 12),
              _AppField(hint: 'الاسم الكامل', controller: _fullname),
              const SizedBox(height: 12),
              _AppField(hint: 'رقم الهاتف', controller: _phone, keyboard: TextInputType.phone),
              const SizedBox(height: 12),
              _AppField(hint: 'كلمة المرور', controller: _password, obscure: true),
              const SizedBox(height: 12),
              _AppField(hint: 'تأكيد كلمة المرور', controller: _confirm, obscure: true),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _register,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : const Text('إنشاء الحساب', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('رجوع إلى تسجيل الدخول'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// ========================= Dashboard with Bottom Navigation =========================
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _index = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title ?? message.data['title'] ?? 'بدون عنوان';
      final body = message.notification?.body ?? message.data['body'] ?? 'بدون محتوى';
      AwesomeDialog(
        context: context,
        dialogType: DialogType.info,
        animType: AnimType.scale,
        title: title,
        desc: body,
        btnOkText: 'موافق',
        btnOkOnPress: () {},
      ).show();
    });

    saveFcmTokenToServer();

    _pages = const [
      HomeTab(),
      AdsTab(),
      DepositTab(),
     // BuyAccountsTab(),
     // DeliveryTab(),

      ProfileTab(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.network('https://naser-next.com/picture/naser-logo.png', height: 36),
            const SizedBox(width: 8),
            const Text('NEXT MEDIA'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                    (_) => false,
              );
            },
          )
        ],
      ),
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'الإعلانات'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'إيداع'),


         // BottomNavigationBarItem(icon: Icon(Icons.store_mall_directory), label: 'شراء الحسابات'),
          //BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: 'توصيل'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الملف الشخصي'),

        ],
      ),



      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SupportChatPage()),
          );
        },
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        label: const Text(
          'Support',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold,
              fontSize:18),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30), // 🔥 كلما زدت الرقم زادت الحواف
        ),
        icon: const Icon(Icons.support_agent, color: Colors.white),
      ),





    );
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _balance = '—';

  final PageController _pageController = PageController();
  Timer? _autoTimer;
  int _current = 0;

  List<Map<String, String>> _slider = [];

  final List<VideoPlayerController?> _videoCtrls = [];

  @override
  void initState() {
    super.initState();
    _fetchBalance();
    _fetchSlider();
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    for (final c in _videoCtrls) {
      c?.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchBalance() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;

    final res = await http.post(
      Uri.parse('https://naser-next.com/app/naoggdgjk/get_balance.php'),
      body: {'username': username},
    );
    if (!mounted) return;
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      setState(() => _balance = (data['balance'] ?? '0').toString());
    }
  }

  Future<void> _fetchSlider() async {
    try {
      // بدّل هذا إلى مسار الـ endpoint الفعلي اللي يرجع صفوف الجدول slider
      final res = await http.get(
        Uri.parse('https://naser-next.com/app/naoggdgjk/get_slider.php'),
      );

      if (res.statusCode != 200) return;

      final raw = jsonDecode(res.body) as List;
      // نبني قائمة العناصر + نركّب الرابط النهائي
      final items = <Map<String, String>>[];
      for (final row in raw) {
        final String rawPath = (row['path'] ?? '').toString();
        final String type = (row['type'] ?? 'image').toString().toLowerCase();
        if (rawPath.isEmpty) continue;

        // استخرج اسم الملف فقط ثم ركّب الرابط النهائي
        final fileName = rawPath.split('/').isNotEmpty
            ? rawPath.split('/').last
            : rawPath;
        final url = 'https://naser-next.com/slider/$fileName';

        items.add({'url': url, 'type': type});
      }

      if (!mounted) return;
      setState(() {
        _slider = items;
      });

      // حضّر Controllers للفيديوهات
      _videoCtrls.clear();
      for (final item in _slider) {
        if (item['type'] == 'video') {
          final c = VideoPlayerController.networkUrl(Uri.parse(item['url']!));
          _videoCtrls.add(c);
          unawaited(_initVideo(c));
        } else {
          _videoCtrls.add(null); // image
        }
      }

      _startAutoSlide();
    } catch (_) {
    }
  }

  Future<void> _initVideo(VideoPlayerController c) async {
    try {
      await c.initialize();
      await c.setLooping(false);
      await c.setVolume(0);
      if (!mounted) return;
      setState(() {});
    } catch (_) {}
  }


  void _startAutoSlide() {
    _autoTimer?.cancel();
    if (_slider.isEmpty) return;
    _autoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _slider.isEmpty) return;
      int next = _current + 1;
      if (next >= _slider.length) next = 0;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }

  void _handlePageChanged(int index) {
    setState(() => _current = index);
    // شغّل الفيديو الحالي وأوقف غيره
    for (int i = 0; i < _videoCtrls.length; i++) {
      final c = _videoCtrls[i];
      if (c == null || !c.value.isInitialized) continue;
      if (i == index) {
        c.play();
      } else {
        c.pause();
        c.seekTo(Duration.zero);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===== بطاقة الرصيد =====
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF7C4DFF), Color(0xFF3F2B96)],
              ),
              boxShadow: const [
                BoxShadow(blurRadius: 24, offset: Offset(0, 12), color: Color(0x22000000)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الرصيد الحالي',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$_balance\$',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        )),
                    IconButton(
                      onPressed: _fetchBalance,
                      icon: const Icon(Icons.refresh, color: Colors.white70),
                    )
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ===== CTA إنشاء إعلان =====
          SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('إنشاء إعلان'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateAdPage()),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // ===== الشركاء =====
          // const Text('شركاؤنا', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: const [
          //     _PartnerCircle(url: 'https://play-lh.googleusercontent.com/BmUViDVOKNJe0GYJe22hsr7juFndRVbvr1fGmHGXqHfJjNAXjd26bfuGRQpVrpJ6YbA=w480-h960-rw'),
          //     _PartnerCircle(url: 'https://play-lh.googleusercontent.com/pLIrAa0PR9yFaK5CAQM0kiF3RZ5kID5srXqBJS8SjmP3wbHtEV--ANqhjv21EEIllb4=s96-rw'),
          //     _PartnerCircle(url: 'https://play-lh.googleusercontent.com/pbh4Y-0rEd7u4ftkiiVurkmnB3x4O_2LtkcFvXTtKwO8f-qCoZieh5zYfHl58d7xbec=w480-h960-rw'),
          //     _PartnerCircle(url: 'https://play-lh.googleusercontent.com/P8T9qWjuAU0Y0ip9_soMFYkgitER-PLfWKrhKXA5eHKUi1qcCdWjs8Py_oQlgd-5bZ-n'),
          //     _PartnerCircle(url: 'https://play-lh.googleusercontent.com/_8mI3rIjh_dlKAK1FGpAJqyGARw8M5zcYSMICEudlN5EuMVClkqCvRfi8zOxIrn6VQ')
          //   ],
          // ),

          const SizedBox(height: 20),

          // ===== السلايدر =====
          if (_slider.isEmpty)
          // Placeholder لو بعده ماكو بيانات
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text('...جاري تحميل السلايدر'),
              ),
            )
          else
            Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: _handlePageChanged,
                      itemCount: _slider.length,
                      itemBuilder: (context, i) {
                        final item = _slider[i];
                        final type = item['type'];
                        final url = item['url']!;
                        if (type == 'video') {
                          final c = _videoCtrls[i];
                          if (c == null || !c.value.isInitialized) {
                            return Container(
                              color: Colors.black12,
                              alignment: Alignment.center,
                              child: const CircularProgressIndicator(),
                            );
                          }
                          return GestureDetector(
                            onTap: () async {
                              // اذا الفيديو صامت، شغل الصوت
                              if (c.value.volume == 0) {
                                await c.setVolume(1); // شغل الصوت
                              }

                              // وقف السلايدر
                              _autoTimer?.cancel();

                              // شغل الفيديو
                              await c.play();

                              // استمع لانتهاء الفيديو
                              c.addListener(() {
                                if (c.value.position >= c.value.duration) {
                                  // رجع الصوت لميوت
                                  c.setVolume(0);
                                  // رجع السلايدر يشتغل
                                  _startAutoSlide();
                                }
                              });
                            },
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: c.value.size.width,
                                height: c.value.size.height,
                                child: VideoPlayer(c),
                              ),
                            ),
                          );

                        } else {
                          return Image.network(url, fit: BoxFit.cover);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Dots indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slider.length, (i) {
                    final selected = i == _current;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 8,
                      width: selected ? 20 : 8,
                      decoration: BoxDecoration(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    );
                  }),
                ),
              ],
            ),
        ],
      ),
    );
  }
}



class _PartnerCircle2 extends StatelessWidget {
  final String url;
  const _PartnerCircle2({required this.url});
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(radius: 14, backgroundImage: NetworkImage(url));
  }
}





class _PartnerCircle extends StatelessWidget {
  final String url;
  const _PartnerCircle({required this.url});
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(radius: 28, backgroundImage: NetworkImage(url));
  }
}

class AdsTab extends StatefulWidget {
  const AdsTab({super.key});
  @override
  State<AdsTab> createState() => _AdsTabState();
}

class _AdsTabState extends State<AdsTab> {
  bool _loading = true;
  List<dynamic> _ads = [];

  @override
  void initState() {
    super.initState();
    _fetchAds();
  }

  Future<void> _fetchAds() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;

    final res = await http.post(
      Uri.parse('https://naser-next.com/app/naoggdgjk/get_ads.php'),
      body: {'username': username},
    );

    if (!mounted) return;
    if (res.statusCode == 200) {
      setState(() {
        _ads = jsonDecode(res.body) as List<dynamic>;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _toggleAd(Map ad) async {
    final res = await http.post(
      Uri.parse('https://naser-next.com/order/pd.php'),
      body: {
        'ad_code': ad['ad_code'],
        'en': ad['state'] == 'active' ? 'stop' : 'start',
        'id': ad['id'].toString(),
        'username': ad['username'],
      },
    );

    if (!mounted) return;
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال الطلب')));
      _fetchAds();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('فشل في الإرسال')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_ads.isEmpty) {
      return const Center(child: Text('لا توجد إعلانات'));
    }

    return RefreshIndicator(
      onRefresh: _fetchAds,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _ads.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final ad = _ads[i] as Map<String, dynamic>;
          final state = (ad['state'] ?? '').toString();
          final active = state.toLowerCase() == 'active';
          return Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Row(
                      children: [
                        const _PartnerCircle2(
                          url: 'https://play-lh.googleusercontent.com/BmUViDVOKNJe0GYJe22hsr7juFndRVbvr1fGmHGXqHfJjNAXjd26bfuGRQpVrpJ6YbA=w480-h960-rw',
                        ),
                        const SizedBox(width: 6),
                        Text(ad['name_of_ad'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),

                    subtitle: Text('الكود: ${ad['ad_code'] ?? '-'}'),
                    trailing: Chip(
                      label: Text(active ? 'نشط' : 'متوقف'),
                      backgroundColor: active ? Colors.green.shade100 : Colors.red.shade100,
                      labelStyle: TextStyle(color: active ? Colors.green.shade800 : Colors.red.shade800),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip('Age ', ad['age']),
                      _infoChip('الميزانية', '\$ ${ad['budget']}'),
                      _infoChip('الإنفاق', ad['all_balanced']),
                      _infoChip('سعر التحويل', ad['convert_price']),
                      _infoChip('عدد التحويلات', ad['no_convert']),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _toggleAd(ad),
                          icon: Icon(active ? Icons.stop_circle : Icons.play_arrow),
                          label: Text(active ? 'إيقاف' : 'تشغيل'),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoChip(String title, dynamic value) {
    return Chip(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      label: Text('$title: ${value ?? '-'}'),
    );
  }
}

class DepositTab extends StatefulWidget {
  const DepositTab({super.key});
  @override
  State<DepositTab> createState() => _DepositTabState();
}

class _DepositTabState extends State<DepositTab> {
  final _phone = TextEditingController();
  final _details = TextEditingController();

  String? _porpos; // only 'tiktok_post' currently
  String? _budget;
  String? _payMethod; // fib, zain_cash
  String? _selectedAd; // name - code
  File? _image;
  List<String> _ads = [];

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _fetchAds();
    _fetchPaymentMethods();
  }

  Future<void> _requestPermissions() async {
    // نخزن كل الصلاحيات الي نحتاجها
    final statuses = await [
      Permission.storage,   // للملفات (اندرويد قديم)
      Permission.photos,    // للصور (iOS & Android 13+)
      Permission.mediaLibrary, // لمكتبة الصور (iOS)
      Permission.camera,    // للكاميرا إذا تحتاج تصور
    ].request();


  }


  List<Map<String, dynamic>> _paymentMethods = [];

  Future<void> _fetchPaymentMethods() async {
    final res = await http.get(
      Uri.parse('https://naser-next.com/app/naoggdgjk/get_payment_methods.php'),
    );

    if (res.statusCode == 200) {
      final data = List<Map<String, dynamic>>.from(jsonDecode(res.body));
      if (!mounted) return;
      setState(() {
        _paymentMethods = data;
      });
    }
  }












  Future<void> _fetchAds() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;

    final res = await http.post(
      Uri.parse('https://naser-next.com/app/naoggdgjk/get_ads_for_payment.php'),
      body: {'username': username},
    );

    if (res.statusCode == 200) {
      final data = List<Map<String, dynamic>>.from(jsonDecode(res.body));
      if (!mounted) return;
      setState(() {
        _ads = data.map((e) => '${e['name_of_ad']} - ${e['ad_code']}').toList();
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<void> _submit() async {
    if (_porpos == null ||
        _budget == null ||
        _payMethod == null ||
        _phone.text.isEmpty ||
        _image == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('يرجى ملء كل الحقول')));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;

    final uri = Uri.parse('https://naser-next.com/app/naoggdgjk/upload_cash_flutter.php');
    final req = http.MultipartRequest('POST', uri)
      ..fields['username'] = username
      ..fields['porpos'] = _porpos!
      ..fields['pay_method'] = _payMethod!
      ..fields['budget'] = _budget!
      ..fields['no_phone'] = _phone.text;

    if (_porpos == 'tiktok_post' && _selectedAd != null) {
      req.fields['any'] = _selectedAd!;
    }
    if (_details.text.isNotEmpty) {
      req.fields['more_detiles'] = _details.text;
    }
    req.files.add(await http.MultipartFile.fromPath('screen_shot_img', _image!.path));

    final res = await req.send();

    if (!mounted) return;
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم الإرسال بنجاح')));
      setState(() {
        _phone.clear();
        _details.clear();
        _porpos = null;
        _budget = null;
        _payMethod = null;
        _selectedAd = null;
        _image = null;
      });
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('حدث خطأ أثناء الإرسال')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _AppDropdown(
                hint: 'الغرض من الإيداع',
                items: const ['tiktok_post'],
                value: _porpos,
                onChanged: (v) => setState(() => _porpos = v),
              ),
              const SizedBox(height: 12),
              if ((_porpos ?? '') == 'tiktok_post' && _ads.isNotEmpty)
                _AppDropdown(
                  hint: 'الإعلان المقصود',
                  items: _ads,
                  value: _selectedAd,
                  onChanged: (v) => setState(() => _selectedAd = v),
                ),
              if ((_porpos ?? '') == 'tiktok_post') const SizedBox(height: 12),
              _AppDropdown(
                hint: 'المبلغ المدفوع',
                items: const ['50', '100', '150', '200'],
                value: _budget,
                onChanged: (v) => setState(() => _budget = v),
              ),
              const SizedBox(height: 12),
              _AppDropdown(
                hint: 'طريقة الدفع',
                items: _paymentMethods.map((e) => e['payment_method'].toString()).toList(),
                value: _payMethod,
                onChanged: (v) {
                  setState(() => _payMethod = v);
                },
              ),
              if (_payMethod != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [

                    IconButton(
                      icon: const Icon(Icons.copy, size: 20, color: Colors.blue),
                      onPressed: () {
                        final value = _paymentMethods
                            .firstWhere((e) => e['payment_method'] == _payMethod)['value']
                            .toString();
                        Clipboard.setData(ClipboardData(text: value));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ رقم البطاقة')),
                        );
                      },
                    ),
                    Expanded(
                      child: Text(
                        "قم بالتحويل إلى هذه البطاقة: "
                            "${_paymentMethods.firstWhere((e) => e['payment_method'] == _payMethod)['value']}",
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      ),
                    ),
                  ],
                ),

              ],

              const SizedBox(height: 12),
              _AppField(hint: 'رقم الهاتف', controller: _phone, keyboard: TextInputType.phone),
              const SizedBox(height: 12),
              _AppField(hint: 'تفاصيل إضافية (اختياري)', controller: _details, maxLines: 3),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(_image == null ? 'اختيار صورة التحويل' : 'تم اختيار الصورة'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('تأكيد الإيداع', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BuyAccountsTab extends StatefulWidget {
  const BuyAccountsTab({super.key});
  @override
  State<BuyAccountsTab> createState() => _BuyAccountsTabState();
}

class _BuyAccountsTabState extends State<BuyAccountsTab> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const SizedBox(height: 8),
          TabBar(
            indicator: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            labelPadding: const EdgeInsets.symmetric(vertical: 8),
            tabs: const [
              Text('حساب جديد'),
              Text('حساب قديم'),
            ],
          ),
          const SizedBox(height: 8),
          const Expanded(
            child: TabBarView(
              children: [
                _BuyNewAccountForm(),
                _BuyOldAccountForm(),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _BuyNewAccountForm extends StatefulWidget {
  const _BuyNewAccountForm();
  @override
  State<_BuyNewAccountForm> createState() => _BuyNewAccountFormState();
}

class _BuyNewAccountFormState extends State<_BuyNewAccountForm> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String? _budget;
  String? _payMethod;
  File? _image;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _image = File(picked.path));
  }








  List<Map<String, dynamic>> _paymentMethods = [];

  Future<void> _fetchPaymentMethods() async {
    final res = await http.get(
      Uri.parse('https://naser-next.com/app/naoggdgjk/get_payment_methods.php'),
    );

    if (res.statusCode == 200) {
      final data = List<Map<String, dynamic>>.from(jsonDecode(res.body));
      if (!mounted) return;
      setState(() {
        _paymentMethods = data;
      });
    }
  }








  Future<void> _submit() async {
    if (_budget == null || _payMethod == null || _phone.text.isEmpty || _email.text.isEmpty || _image == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('يرجى ملء جميع الحقول')));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;

    final uri = Uri.parse('https://naser-next.com/order/pd.php');
    final req = http.MultipartRequest('POST', uri)
      ..fields['username'] = username
      ..fields['porpos'] = 'pay_new_account'
      ..fields['budget'] = _budget!
      ..fields['pay_method'] = _payMethod!
      ..fields['no_phone'] = _phone.text
      ..fields['more_detiles'] = _email.text
      ..files.add(await http.MultipartFile.fromPath('screen_shot_img', _image!.path));

    final res = await req.send();

    if (!mounted) return;
    if (res.statusCode >= 200 && res.statusCode < 400) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم إرسال الطلب بنجاح')));
      setState(() {
        _phone.clear();
        _email.clear();
        _budget = null;
        _payMethod = null;
        _image = null;
      });
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('فشل في إرسال الطلب')));
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchPaymentMethods();
  }



  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _AppDropdown(
                hint: 'نوع الحساب',
                items: const {
                  'newnoactive': '\$حساب جديد غير مفعل - 50',
                  'newactive': '\$حساب جديد مفعل بإعلانك - 90',
                }.values
                    .toList(),
                // we'll map labels to keys on submit via selected text
                value: _budget,
                onChanged: (v) => setState(() => _budget = v),
              ),
              const SizedBox(height: 12),
              _AppDropdown(
                hint: 'طريقة الدفع',
                items: _paymentMethods.map((e) => e['payment_method'].toString()).toList(),
                value: _payMethod,
                onChanged: (v) {
                  setState(() => _payMethod = v);
                },
              ),
              if (_payMethod != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [

                    IconButton(
                      icon: const Icon(Icons.copy, size: 20, color: Colors.blue),
                      onPressed: () {
                        final value = _paymentMethods
                            .firstWhere((e) => e['payment_method'] == _payMethod)['value']
                            .toString();
                        Clipboard.setData(ClipboardData(text: value));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ رقم البطاقة')),
                        );
                      },
                    ),
                    Expanded(
                      child: Text(
                        "قم بالتحويل إلى هذه البطاقة: "
                            "${_paymentMethods.firstWhere((e) => e['payment_method'] == _payMethod)['value']}",
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      ),
                    ),
                  ],
                ),

              ],

              const SizedBox(height: 12),
              _AppField(hint: 'رقم الواتساب', controller: _phone),
              const SizedBox(height: 12),
              _AppField(hint: 'الإيميل (الجديد)', controller: _email),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(_image == null ? 'اختيار صورة التحويل' : 'تم اختيار الصورة'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('تأكيد الطلب', style: TextStyle(fontSize: 18)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _BuyOldAccountForm extends StatefulWidget {
  const _BuyOldAccountForm();
  @override
  State<_BuyOldAccountForm> createState() => _BuyOldAccountFormState();
}

class _BuyOldAccountFormState extends State<_BuyOldAccountForm> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String? _budget; // 450/600/900/1400 (labels)
  String? _payMethod; // fib / zain_cash
  File? _image;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<void> _submit() async {
    if (_budget == null || _payMethod == null || _phone.text.isEmpty || _email.text.isEmpty || _image == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('يرجى ملء جميع الحقول')));
      return;
    }











    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;

    final uri = Uri.parse('https://naser-next.com/order/pd.php');
    final req = http.MultipartRequest('POST', uri)
      ..fields['username'] = username
      ..fields['porpos'] = 'old_account'
      ..fields['budget'] = _budget!
      ..fields['pay_method'] = _payMethod!
      ..fields['no_phone'] = _phone.text
      ..fields['more_detiles'] = _email.text
      ..files.add(await http.MultipartFile.fromPath('screen_shot_img', _image!.path));

    final res = await req.send();

    if (!mounted) return;
    if (res.statusCode >= 200 && res.statusCode < 400) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم إرسال الطلب بنجاح')));
      setState(() {
        _phone.clear();
        _email.clear();
        _budget = null;
        _payMethod = null;
        _image = null;
      });
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('فشل في إرسال الطلب')));
    }
  }








  List<Map<String, dynamic>> _paymentMethods = [];

  Future<void> _fetchPaymentMethods() async {
    final res = await http.get(
      Uri.parse('https://naser-next.com/app/naoggdgjk/get_payment_methods.php'),
    );

    if (res.statusCode == 200) {
      final data = List<Map<String, dynamic>>.from(jsonDecode(res.body));
      if (!mounted) return;
      setState(() {
        _paymentMethods = data;
      });
    }
  }








  @override
  void initState() {
    super.initState();
    _fetchPaymentMethods(); // ✨ لازم تستدعيها هنا
  }

  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _AppDropdown(
                hint: 'نوع الحساب',
                items: const [
                  '\$حساب تم الانفاق فيه 500\$ السعر 450',
                  '\$حساب تم الانفاق فيه 1000\$ السعر 600',
                  '\$حساب تم الانفاق فيه 2000\$ السعر 900',
                  '\$حساب تم الانفاق فيه 5000\$ السعر 1400',
                ],
                value: _budget,
                onChanged: (v) => setState(() => _budget = v),
              ),
              const SizedBox(height: 12),
              _AppDropdown(
                hint: 'طريقة الدفع',
                items: _paymentMethods.map((e) => e['payment_method'].toString()).toList(),
                value: _payMethod,
                onChanged: (v) {
                  setState(() => _payMethod = v);
                },
              ),
              if (_payMethod != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [

                    IconButton(
                      icon: const Icon(Icons.copy, size: 20, color: Colors.blue),
                      onPressed: () {
                        final value = _paymentMethods
                            .firstWhere((e) => e['payment_method'] == _payMethod)['value']
                            .toString();
                        Clipboard.setData(ClipboardData(text: value));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ رقم البطاقة')),
                        );
                      },
                    ),
                    Expanded(
                      child: Text(
                        "قم بالتحويل إلى هذه البطاقة: "
                            "${_paymentMethods.firstWhere((e) => e['payment_method'] == _payMethod)['value']}",
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      ),
                    ),
                  ],
                ),

              ],

              const SizedBox(height: 12),
              _AppField(hint: 'رقم الواتساب', controller: _phone),
              const SizedBox(height: 12),
              _AppField(hint: 'الإيميل (الجديد)', controller: _email),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(_image == null ? 'اختيار صورة التحويل' : 'تم اختيار الصورة'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('تأكيد الطلب', style: TextStyle(fontSize: 18)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _username = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _username = prefs.getString('username') ?? '—');
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              child: Text(
                _username.isEmpty ? '?' : _username.characters.first.toUpperCase(),
                style: const TextStyle(fontSize: 28),
              ),
            ),
            const SizedBox(height: 16),
            Text(_username, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text('الملف الشخصي', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// ========================= Create Ad Page (unchanged API, modern UI) =========================
class CreateAdPage extends StatefulWidget {
  const CreateAdPage({super.key});
  @override
  State<CreateAdPage> createState() => _CreateAdPageState();
}

class _CreateAdPageState extends State<CreateAdPage> {
  final nameController = TextEditingController();
  final whatsappController = TextEditingController();
  final adCodeController = TextEditingController();
  final videoLinkController = TextEditingController();

  String? selectedBudget;
  List<String> selectedAges = [];
  List<String> selectedGenders = [];

  Future<void> _createAd() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');

    if (username == null ||
        nameController.text.isEmpty ||
        whatsappController.text.isEmpty ||
        adCodeController.text.isEmpty ||
        videoLinkController.text.isEmpty ||
        selectedBudget == null ||
        selectedAges.isEmpty ||
        selectedGenders.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('يرجى ملء جميع الحقول')));
      return;
    }

    final res = await http.post(
      Uri.parse('https://naser-next.com/app/naoggdgjk/new_ad_flutter.php'),
      body: {
        'username': username,
        'name_of_ad': nameController.text.trim(),
        'whatsapp_link': whatsappController.text.trim(),
        'ad_code': adCodeController.text.trim(),
        'video_link': videoLinkController.text.trim(),
        'budget': selectedBudget,
        // نحول القوائم إلى نص مفصول بفاصلة
        'age': selectedAges.join(','),
        'gender': selectedGenders.join(','),
      },
    );

    if (!mounted) return;
    if (res.statusCode == 200 && res.body.trim() == 'success') {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم إنشاء الإعلان بنجاح')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('فشل إنشاء الإعلان')));
    }
  }

  Widget _buildMultiSelect(
      String title, List<String> options, List<String> selectedList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          children: options.map((option) {
            final isSelected = selectedList.contains(option);
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    selectedList.add(option);
                  } else {
                    selectedList.remove(option);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء إعلان جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AppField(hint: 'اسم الإعلان', controller: nameController),
                const SizedBox(height: 12),
                _AppField(hint: 'رابط الواتساب', controller: whatsappController),
                const SizedBox(height: 12),
                _AppField(hint: 'الكود الإعلاني', controller: adCodeController),
                const SizedBox(height: 12),
                _AppField(hint: 'رابط الفيديو', controller: videoLinkController),
                const SizedBox(height: 12),
                _AppDropdown(
                  hint: 'حدد الميزانية',
                  items: const ['50', '100', '150', '200'],
                  value: selectedBudget,
                  onChanged: (v) => setState(() => selectedBudget = v),
                ),
                const SizedBox(height: 12),
                _buildMultiSelect(
                    'اختر الأعمار', ['18-24', '25-30', '31-40', '55+'], selectedAges),
                const SizedBox(height: 12),
                _buildMultiSelect(
                    'اختر الجنس', ['male', 'female'], selectedGenders),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _createAd,
                    child: const Text('إنشاء الإعلان',
                        style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========================= Small UI helpers =========================
class _AppField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final int maxLines;
  final TextInputType? keyboard;

  const _AppField({
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.maxLines = 1,
    this.keyboard,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      maxLines: maxLines,
      keyboardType: keyboard,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      textDirection: TextDirection.rtl,
    );
  }
}

class _AppDropdown extends StatelessWidget {
  final String hint;
  final List<String> items;
  final String? value;
  final ValueChanged<String?> onChanged;

  const _AppDropdown({
    required this.hint,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }
}




class SupportChatPage extends StatefulWidget {
  const SupportChatPage({super.key});
  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) {
      setState(() => _loading = false);
      return;
    }

    final res = await http.post(
      Uri.parse('https://naser-next.com/support/fetch.php'),
      body: {'username': username},
    );

    if (!mounted) return;
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List;
      setState(() {
        messages = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });

      // امنع القفز قبل ما يتّصل الكنترولر فعلاً
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future.delayed(const Duration(milliseconds: 50));
        if (!mounted) return;
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    if (username == null) return;

    final res = await http.post(
      Uri.parse('https://naser-next.com/support/process_flutter.php'),
      body: {'username': username, 'message': text},
    );

    if (!mounted) return;
    if (res.statusCode == 200 && res.body.trim() == 'done') {
      messageController.clear();
      await _fetchMessages();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فشل في الإرسال')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدعم الفني')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (context, i) {
                  final msg = messages[i];
                  final isUser = (msg['source'] == 'service');
                  return Align(
                    alignment:
                    isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(msg['message'] ?? ''),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      decoration: InputDecoration(
                        hintText: 'اكتب مشكلتك هنا',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _sendMessage,
                      style: ElevatedButton.styleFrom(
                        // نفس ستايلك القديم تقريبًا
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

                        // أهم شي هنا لأن الزر داخل Row:
                        minimumSize: const Size(0, 48), // لا تستخدم infinity داخل Row
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: const Text('إرسال'),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}




class DeliveryTab extends StatefulWidget {
  const DeliveryTab({super.key});

  @override
  State<DeliveryTab> createState() => _DeliveryTabState();
}

class _DeliveryTabState extends State<DeliveryTab> {
  final _formKey = GlobalKey<FormState>();

  final _productName = TextEditingController();
  final _quantity = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _details = TextEditingController();

  String? _selectedProvince;

  final List<String> _provinces = const [
    'بغداد', 'البصرة', 'النجف', 'كربلاء', 'ميسان',
    'ذي قار', 'واسط', 'الديوانية', 'المثنى',
    'ديالى', 'بابل', 'صلاح الدين', 'نينوى',
    'كركوك', 'الأنبار', 'أربيل', 'دهوك', 'السليمانية'
  ];

  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final res = await http.post(
      Uri.parse('https://naser-next.com/app/naoggdgjk/delivery.php'),
      body: {
        'product_name': _productName.text.trim(),
        'quantity': _quantity.text.trim(),
        'phone': _phone.text.trim(),
        'province': _selectedProvince,
        'address': _address.text.trim(),
        'details': _details.text.trim(),
      },
    );

    setState(() => _loading = false);

    if (!mounted) return;

    if (res.statusCode == 200 && res.body.trim() == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال الطلب بنجاح')),
      );
      _productName.clear();
      _quantity.clear();
      _phone.clear();
      _address.clear();
      _details.clear();

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فشل إرسال الطلب')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _AppField(
                  hint: 'اسم المنتج',
                  controller: _productName,
                ),
                const SizedBox(height: 12),
                _AppField(
                  hint: 'عدد القطع',
                  controller: _quantity,
                  keyboard: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _AppField(
                  hint: 'رقم الهاتف',
                  controller: _phone,
                  keyboard: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedProvince,
                  decoration: InputDecoration(
                    hintText: 'المحافظة',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _provinces
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedProvince = v),
                  validator: (value) => value == null ? 'اختر المحافظة' : null,
                ),
                const SizedBox(height: 12),
                _AppField(
                  hint: 'العنوان الكامل (مثال: بغداد - الرصافة - الكرادة داخل)',
                  controller: _address,
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _AppField(
                  hint: 'تفاصيل إضافية (اختياري)',
                  controller: _details,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const CircularProgressIndicator()
                        : const Text('إرسال الطلب', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
