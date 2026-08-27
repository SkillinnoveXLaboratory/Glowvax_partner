class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://glow.digitalleadpro.com/api/v1';

  // Auth
  static const String sendOtp = '/auth/send-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String logout = '/auth/logout';
  static const String refresh = '/auth/refresh';

  // Partner profile
  static const String partnersRegister = '/partners/register';
  static const String partners = '/partners';
  static const String usersMe = '/users/me';
  static const String categories = '/categories';
  static String partnerKyc(String partnerId) => '/partners/$partnerId/kyc';

  // Staff
  static String staffPartner(String partnerId) => '/staff/partner/$partnerId';
  static String staffMember(String partnerId, String staffId) => '/staff/partner/$partnerId/$staffId';
  static String staffSchedule(String partnerId, String staffId) => '/staff/partner/$partnerId/$staffId/schedule';
  static String staffSlots(String partnerId, String staffId) => '/staff/partner/$partnerId/$staffId/slots';
  static String staffBookings(String partnerId, String staffId) => '/staff/partner/$partnerId/$staffId/bookings';
  static String staffAssign(String partnerId, String staffId) => '/staff/partner/$partnerId/$staffId/assign';
  static String staffLeaves(String partnerId, String staffId) => '/staff/partner/$partnerId/$staffId/leaves';
  static String staffEarnings(String partnerId, String staffId) => '/staff/partner/$partnerId/$staffId/earnings';
  static const String staffInvite = '/staff/invite';

  // Bookings
  static String partnerBookings(String partnerId) => '/bookings/partner/$partnerId';
  static String booking(String id) => '/bookings/$id';
  static String bookingConfirm(String id) => '/bookings/$id/confirm';
  static String bookingStart(String id) => '/bookings/$id/start';
  static String bookingComplete(String id) => '/bookings/$id/complete';
  static String bookingReject(String id) => '/bookings/$id/reject';

  // Services
  static String partnerServices(String partnerId) => '/services/partner/$partnerId';
  static String partnerService(String partnerId, String serviceId) => '/services/partner/$partnerId/$serviceId';

  // Reviews
  static String partnerReviews(String partnerId) => '/reviews/partner/$partnerId';
  static String partnerReviewSummary(String partnerId) => '/reviews/partner/$partnerId/summary';
  static String reviewReply(String reviewId) => '/reviews/$reviewId/reply';

  // Partner profile extras
  static String partnerAvailability(String partnerId) => '/partners/$partnerId/availability';
  static String partnerSlots(String partnerId) => '/partners/$partnerId/slots';
  static String partnerBlockSlots(String partnerId) => '/partners/$partnerId/slots/block';
  static String partnerGallery(String partnerId) => '/partners/$partnerId/gallery';
  static String partnerTips(String partnerId) => '/partners/$partnerId/tips';

  // Earnings & wallet
  static String partnerEarnings(String partnerId) => '/partners/$partnerId/earnings';
  static String partnerEarningTransactions(String partnerId) => '/partners/$partnerId/earnings/transactions';
  static String partnerWallet(String partnerId) => '/wallet/partner/$partnerId';
  static String partnerPayout(String partnerId) => '/wallet/partner/$partnerId/payout';

  // Analytics
  static String partnerAnalytics(String partnerId) => '/analytics/partner/$partnerId';
  static String partnerStats(String partnerId) => '/partners/$partnerId/stats';

  static const Duration connectTimeout = Duration(seconds: 30);
}
