import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'providers/user_provider.dart';
import 'providers/address_provider.dart';
import 'providers/product_provider.dart';

import 'providers/wishlist_provider.dart';
import 'providers/cart_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProxyProvider<UserProvider, AddressProvider>(
          create: (_) => AddressProvider(),
          update: (_, userProvider, addressProvider) {
            addressProvider!.initialize(userProvider.authUser?.uid);
            return addressProvider;
          },
        ),
        ChangeNotifierProxyProvider<UserProvider, WishlistProvider>(
          create: (_) => WishlistProvider(),
          update: (_, userProvider, wishlistProvider) {
            wishlistProvider!.initialize(userProvider.authUser?.uid);
            return wishlistProvider;
          },
        ),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const OneManApp(),
    ),
  );
}

class OneManApp extends StatelessWidget {
  const OneManApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ONE MAN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
