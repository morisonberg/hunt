import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'firebase_options.dart';
import 'screens/online.dart';
import 'screens/offline.dart';
import 'screens/about.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform,);
  const bool kReleaseMode = bool.fromEnvironment('dart.vm.product');
  // App Check の初期化
  await FirebaseAppCheck.instance.activate(
    // Androidに適用する場合
    //androidProvider:AndroidProvider.debug,
    androidProvider: kReleaseMode ? AndroidProvider.playIntegrity : AndroidProvider.debug,
    // iOSに適用する場合
    //appleProvider:AppleProvider.debug,
    appleProvider: kReleaseMode ? AppleProvider.deviceCheck : AppleProvider.debug,
  );
  runApp(
    ProviderScope(child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '狩りMAPかりうど兵庫R5',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: NavigationExample()
    );
  }
}

class NavigationExample extends StatefulWidget {
  NavigationExample({Key? key}) : super(key: key);

  @override
  _NavigationExampleState createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<NavigationExample> {
  List<Widget> _screens = [];

  int _selectedIndex = 0;
  String _path = '';

  @override
  void initState() {
    super.initState();
    _screens = [
      Online(),
      Offline(path:_path),
      About(),
    ];
  }

  void _onItemTapped(int index) async {
      Future(() {
        return getApplicationDocumentsDirectory();
      }).then((value) {
        setState(() {
          _selectedIndex = index;
          _path = value.path;
          _screens = [
            Online(),
            Offline(path:_path),
            About(),
          ];
        });
      });
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: "地図",
            backgroundColor: Colors.grey, // 色を指定
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.block_flipped),
            label: "圏外時地図",
            backgroundColor: Colors.grey, // 色を指定
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: "このアプリについて",
            backgroundColor: Colors.grey, // 色を指定
          ),
        ],
      ),
    );
  }
}


