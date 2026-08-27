import 'package:flutter/material.dart';
import '../../core/logging/app_logger.dart';
import 'app_routes.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/otp_screen.dart';
import '../../presentation/screens/auth/kyc_screen.dart';
import '../../presentation/screens/main/main_shell.dart';
import '../../presentation/screens/staff/add_staff_screen.dart';
import '../../presentation/screens/staff/add_service_screen.dart';
import '../../presentation/screens/staff/staff_detail_screen.dart';
import '../../presentation/screens/bookings/booking_detail_screen.dart';
import '../../presentation/screens/profile/edit_profile_screen.dart';
import '../../presentation/screens/profile/reviews_screen.dart';
import '../../presentation/screens/staff/service_detail_screen.dart';
import '../../presentation/screens/profile/availability_screen.dart';

class RouteGenerator {
  RouteGenerator._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    AppLogger.info('Navigate: ${settings.name}');
    switch (settings.name) {
      case AppRoutes.splash:
        return _build(const SplashScreen(), settings);
      case AppRoutes.login:
        return _build(const LoginScreen(), settings);
      case AppRoutes.register:
        return _build(const RegisterScreen(), settings);
      case AppRoutes.otp:
        return _build(const OtpScreen(), settings);
      case AppRoutes.kyc:
        return _build(const KycScreen(), settings);
      case AppRoutes.main:
        final initialTab = settings.arguments is int ? settings.arguments as int : 0;
        return _build(MainShell(initialTab: initialTab), settings);
      case AppRoutes.addStaff:
        return _build(const AddStaffScreen(), settings);
      case AppRoutes.addService:
        return _build(const AddServiceScreen(), settings);
      case AppRoutes.bookingDetail:
        final id = settings.arguments as String? ?? '';
        return _build(BookingDetailScreen(bookingId: id), settings);
      case AppRoutes.staffDetail:
        final staffId = settings.arguments as String? ?? '';
        return _build(StaffDetailScreen(staffId: staffId), settings);
      case AppRoutes.serviceDetail:
        final serviceId = settings.arguments as String? ?? '';
        return _build(ServiceDetailScreen(serviceId: serviceId), settings);
      case AppRoutes.editProfile:
        return _build(const EditProfileScreen(), settings);
      case AppRoutes.reviews:
        return _build(const ReviewsScreen(), settings);
      case AppRoutes.availability:
        return _build(const AvailabilityScreen(), settings);
      default:
        return _build(const SplashScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _build(Widget screen, RouteSettings settings) {
    return MaterialPageRoute(settings: settings, builder: (_) => screen);
  }
}
