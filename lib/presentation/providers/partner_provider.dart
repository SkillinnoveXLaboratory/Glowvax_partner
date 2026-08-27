import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/bookable_slot_model.dart';
import '../../data/models/partner_extras_model.dart';
import '../../data/repositories/partner_repository.dart';

class PartnerProvider extends ChangeNotifier {
  final PartnerRepository _repo;
  PartnerProvider(this._repo);

  List<AvailabilitySlotModel> _availability = [];
  List<BookableSlotModel> _bookableSlots = [];
  DateTime? _slotsDate;
  PartnerStatsModel? _stats;
  bool _isLoading = false;
  bool _isSavingAvailability = false;
  String? _error;

  List<AvailabilitySlotModel> get availability => _availability;
  List<BookableSlotModel> get bookableSlots => _bookableSlots;
  DateTime? get slotsDate => _slotsDate;
  PartnerStatsModel? get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isSavingAvailability => _isSavingAvailability;
  String? get error => _error;

  Future<void> loadAvailability() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _availability = await _repo.getAvailability();
      if (_availability.isEmpty) _availability = _defaultWeek();
    } catch (e) {
      _error = safeErrorMessage(e);
      _availability = _defaultWeek();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveAvailability() async {
    if (_isSavingAvailability) return false;
    _isSavingAvailability = true;
    _error = null;
    notifyListeners();
    try {
      final toSave = _availability
          .where((slot) => slot.isAvailable)
          .map(
            (slot) => AvailabilitySlotModel(
              day: slot.day,
              startTime: slot.startTime,
              endTime: slot.endTime,
              isAvailable: true,
            ),
          )
          .toList();
      if (toSave.isEmpty) {
        _error = 'Enable at least one day before saving booking hours';
        return false;
      }
      _availability = await _repo.updateAvailability(toSave);
      notifyListeners();
      return true;
    } catch (e) {
      _error = safeErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isSavingAvailability = false;
      notifyListeners();
    }
  }

  Future<void> loadBookableSlots(DateTime date) async {
    _slotsDate = date;
    _isLoading = true;
    notifyListeners();
    try {
      _bookableSlots = await _repo.getBookableSlots(date);
    } catch (e) {
      _error = safeErrorMessage(e);
      _bookableSlots = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> blockSlot({
    required DateTime date,
    required String startTime,
    required String endTime,
  }) async {
    try {
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      await _repo.blockSlot(
        date: dateStr,
        startTime: startTime,
        endTime: endTime,
      );
      await loadBookableSlots(date);
      return true;
    } catch (e) {
      _error = safeErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> loadStats() async {
    try {
      _stats = await _repo.getStats();
      notifyListeners();
    } catch (_) {}
  }

  void updateSlot(int index, AvailabilitySlotModel slot) {
    if (index < 0 || index >= _availability.length) return;
    _availability = List.of(_availability)..[index] = slot;
    notifyListeners();
  }

  List<AvailabilitySlotModel> _defaultWeek() => const [
    AvailabilitySlotModel(day: 'mon', startTime: '09:00', endTime: '18:00'),
    AvailabilitySlotModel(day: 'tue', startTime: '09:00', endTime: '18:00'),
    AvailabilitySlotModel(day: 'wed', startTime: '09:00', endTime: '18:00'),
    AvailabilitySlotModel(day: 'thu', startTime: '09:00', endTime: '18:00'),
    AvailabilitySlotModel(day: 'fri', startTime: '09:00', endTime: '18:00'),
    AvailabilitySlotModel(day: 'sat', startTime: '10:00', endTime: '16:00'),
    AvailabilitySlotModel(
      day: 'sun',
      startTime: '10:00',
      endTime: '16:00',
      isAvailable: false,
    ),
  ];
}
