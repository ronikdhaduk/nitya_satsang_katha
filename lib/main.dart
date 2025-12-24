import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:nitya_satsang_katha/data/network/network_api_services.dart';
import 'package:nitya_satsang_katha/utils/app_color_const.dart';
import 'package:nitya_satsang_katha/view/home/home_page.dart';
import 'package:nitya_satsang_katha/view/login/login_page.dart';
import 'package:nitya_satsang_katha/view_model/book_view_model/book_view_model.dart';
import 'package:nitya_satsang_katha/view_model/favorite_view_model/is_favorite_list_view_model.dart';
import 'package:nitya_satsang_katha/view_model/login_view_model/login_page_view_model.dart';
import 'package:nitya_satsang_katha/view_model/grantha_view_model/grantha_view_model.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import 'component/html_highlighter_provider.dart';
import 'models/all_grantha/all_fetch_grantha_data_model.dart';
import 'models/book_models/categories_with_books_model.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: FirebaseOptions(
          apiKey: "AIzaSyCAWTVVkOpy5P3Dd46jAt1nzwrGApy5PJI",
          appId: "1:537903832297:android:f261011815d77fef096478",
          messagingSenderId: "537903832297",
          projectId: "pcsapp-2316f",
          storageBucket: "pcsapp-2316f.firebasestorage.app"
      ));
  FlutterError.onError = (errorDetails){
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack){
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true ;
  };
  await Hive.initFlutter();

  // Register all adapters
  Hive.registerAdapter(AllFetchGranthaDataAdapter());
  Hive.registerAdapter(GranthDataAdapter());
  Hive.registerAdapter(MainIndexAdapter());
  Hive.registerAdapter(SubIndexAdapter());
  Hive.registerAdapter(DescriptionDataAdapter());

  // register categories with books adapter
  Hive.registerAdapter(CategoriesWithBooksAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(BookAdapter());
  Hive.registerAdapter(DescriptionsAdapter());

  // Open box
  await Hive.openBox("granthBox");
  await Hive.openBox("bookDb");

  print(" Hive initialized successfully");
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return MultiProvider(
        providers: [
          // ChangeNotifierProvider(create: (context) => MainIndexViewModel()..mainIndexApi(context)),
          ChangeNotifierProvider(create: (context) => HtmlHighlighterProvider()),
          ChangeNotifierProvider(create: (context) => GranthaViewModel()),
          ChangeNotifierProvider(create: (context) => BookViewModel()),
          ChangeNotifierProvider(create: (context) => IsFavoriteListViewModel()),
          ChangeNotifierProvider(create: (context) => LoginPageViewModel()),
        ],
        child: MaterialApp(
          title: 'Satsang Katha SGVP',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            scaffoldBackgroundColor: Colors.grey.shade200,
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey.shade100,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: Colors.white)),
            // cardTheme: CardTheme(
            //   color: Colors.white,
            // ),
            textSelectionTheme: TextSelectionThemeData(
              selectionColor: Colors.pink.withOpacity(0.4),
              selectionHandleColor: AppColorConst.primaryColor,
              cursorColor: Colors.blue,
            ),
            useMaterial3: true,
          ),
          home: SplashScreen(),
          navigatorObservers: [routeObserver],
        ),
      );
    });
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
    // TODO: implement initState
    super.initState();
    if (NetworkApiServices().localStorage.read("isLogin").toString() == "success") {
      Timer(Duration(seconds: 2), () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePage(), ));
      });
    } else {
      Timer(Duration(seconds: 2), () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }
}
