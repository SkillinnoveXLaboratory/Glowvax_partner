import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/partner_booking_model.dart';
import '../../data/repositories/booking_repository.dart';

class BookingProvider extends ChangeNotifier {
  final BookingRepository _repo;
  BookingProvider(this._repo);

  List<PartnerBookingModel> _bookings = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  String _filter = 'all';

  List<PartnerBookingModel> get bookings {
    if (_filter == 'all') return _bookings;
    return _bookings.where((b) {
      switch (_filter) {
        case 'pending':
          return b.status == PartnerBookingStatus.pending;
        case 'active':
          return b.status == PartnerBookingStatus.accepted ||
              b.status == PartnerBookingStatus.inProgress;
        case 'completed':
          return b.status == PartnerBookingStatus.completed;
        default:
          return true;
      }
    }).toList();
  }

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  String get filter => _filter;
  int get pendingCount =>
      _bookings.where((b) => b.status == PartnerBookingStatus.pending).length;
  int get allCount => _bookings.length;
  int get activeCount => _bookings
      .where(
        (b) =>
            b.status == PartnerBookingStatus.accepted ||
            b.status == PartnerBookingStatus.inProgress,
      )
      .length;
  int get completedCount => _bookings
      .where((b) => b.status == PartnerBookingStatus.completed)
      .length;

  int countForFilter(String filter) {
    switch (filter) {
      case 'pending':
        return pendingCount;
      case 'active':
        return activeCount;
      case 'completed':
        return completedCount;
      default:
        return allCount;
    }
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> loadBookings({bool force = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _bookings = await _repo.getBookings(forceRefresh: force);
    } catch (e) {
      _error = safeErrorMessage(e);
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<void> acceptBooking(String id) =>
      _updateStatus(id, PartnerBookingStatus.accepted);
  Future<void> rejectBooking(String id) =>
      _updateStatus(id, PartnerBookingStatus.cancelled);
  Future<void> completeBooking(String id) =>
      _updateStatus(id, PartnerBookingStatus.completed);
  Future<void> startBooking(String id) =>
      _updateStatus(id, PartnerBookingStatus.inProgress);

  Future<void> assignStaff(
    String bookingId,
    String staffId,
    String staffName,
  ) async {
    await _repo.assignStaff(bookingId, staffId, staffName);
    await loadBookings(force: true);
  }

  Future<PartnerBookingModel?> getBookingById(String id) =>
      _repo.getBookingById(id);

  Future<void> _updateStatus(String id, PartnerBookingStatus status) async {
    await _repo.updateBookingStatus(id, status);
    await loadBookings(force: true);
  }
}
