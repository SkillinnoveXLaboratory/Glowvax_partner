import '../models/partner_booking_model.dart';
import '../models/earning_model.dart';

abstract class BookingRepository {
  Future<List<PartnerBookingModel>> getBookings({bool forceRefresh = false});
  Future<List<PartnerBookingModel>> getPendingBookings();
  Future<PartnerBookingModel?> getBookingById(String id);
  Future<void> updateBookingStatus(String id, PartnerBookingStatus status);
  Future<void> assignStaff(String bookingId, String staffId, String staffName);
}

abstract class DashboardRepository {
  Future<DashboardStatsModel> getStats({bool forceRefresh = false});
}
