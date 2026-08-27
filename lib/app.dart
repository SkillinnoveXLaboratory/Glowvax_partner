import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'core/routes/app_routes.dart';
import 'core/routes/route_generator.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/booking_repository.dart';
import 'data/repositories/staff_repository.dart';
import 'data/repositories/service_repository.dart';
import 'data/repositories/earning_repository.dart';
import 'data/repositories/api_auth_repository.dart';
import 'data/repositories/api_booking_repository.dart';
import 'data/repositories/api_staff_repository.dart';
import 'data/repositories/api_service_repository.dart';
import 'data/repositories/api_earning_repository.dart';
import 'data/repositories/api_review_repository.dart';
import 'data/repositories/api_partner_repository.dart';
import 'data/repositories/review_repository.dart';
import 'data/repositories/partner_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/dashboard_provider.dart';
import 'presentation/providers/booking_provider.dart';
import 'presentation/providers/staff_provider.dart';
import 'presentation/providers/service_provider.dart';
import 'presentation/providers/earning_provider.dart';
import 'presentation/providers/review_provider.dart';
import 'presentation/providers/partner_provider.dart';
import 'presentation/providers/theme_provider.dart';

class GlowvaxPartnerApp extends StatelessWidget {
  const GlowvaxPartnerApp({
    super.key,
    required this.tokenStorage,
    required this.themeProvider,
  });

  final TokenStorage tokenStorage;
  final ThemeProvider themeProvider;

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient(tokenStorage: tokenStorage);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        Provider<TokenStorage>.value(value: tokenStorage),
        Provider<ApiClient>.value(value: apiClient),
        Provider<AuthRepository>(
          create: (_) =>
              ApiAuthRepository(client: apiClient, tokenStorage: tokenStorage),
        ),
        Provider<BookingRepository>(
          create: (_) => ApiBookingRepository(
            client: apiClient,
            tokenStorage: tokenStorage,
          ),
        ),
        Provider<StaffRepository>(
          create: (_) => ApiStaffRepository(
            client: apiClient,
            tokenStorage: tokenStorage,
          ),
        ),
        Provider<ServiceRepository>(
          create: (_) => ApiServiceRepository(
            client: apiClient,
            tokenStorage: tokenStorage,
          ),
        ),
        Provider<EarningRepository>(
          create: (_) => ApiEarningRepository(
            client: apiClient,
            tokenStorage: tokenStorage,
          ),
        ),
        Provider<ReviewRepository>(
          create: (_) => ApiReviewRepository(
            client: apiClient,
            tokenStorage: tokenStorage,
          ),
        ),
        Provider<PartnerRepository>(
          create: (_) => ApiPartnerRepository(
            client: apiClient,
            tokenStorage: tokenStorage,
          ),
        ),
        Provider<DashboardRepository>(
          create: (_) => ApiDashboardRepository(
            client: apiClient,
            tokenStorage: tokenStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (c) => AuthProvider(c.read<AuthRepository>()),
        ),
        ChangeNotifierProvider(
          create: (c) => DashboardProvider(c.read<DashboardRepository>()),
        ),
        ChangeNotifierProvider(
          create: (c) => BookingProvider(c.read<BookingRepository>()),
        ),
        ChangeNotifierProvider(
          create: (c) => StaffProvider(c.read<StaffRepository>()),
        ),
        ChangeNotifierProvider(
          create: (c) => ServiceProvider(c.read<ServiceRepository>()),
        ),
        ChangeNotifierProvider(
          create: (c) => EarningProvider(c.read<EarningRepository>()),
        ),
        ChangeNotifierProvider(
          create: (c) => ReviewProvider(c.read<ReviewRepository>()),
        ),
        ChangeNotifierProvider(
          create: (c) => PartnerProvider(c.read<PartnerRepository>()),
        ),
      ],
child: Consumer<ThemeProvider>(
            builder: (context, theme, _) {
              final isDark = theme.isDark;
              SystemChrome.setSystemUIOverlayStyle(
                SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                  statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
                  systemNavigationBarColor: AppColors.background,
                  systemNavigationBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                ),
              );
              return MaterialApp(
                key: ValueKey('app-theme-${theme.mode.name}'),
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: theme.mode,
                initialRoute: AppRoutes.splash,
                onGenerateRoute: RouteGenerator.generateRoute,
              );
            },
          ),
    );
  }
}
