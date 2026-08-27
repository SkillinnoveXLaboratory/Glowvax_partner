import 'package:flutter/foundation.dart';
import '../../core/network/api_exception.dart';
import '../../data/models/partner_extras_model.dart';
import '../../data/models/staff_model.dart';
import '../../data/repositories/staff_repository.dart';

class StaffProvider extends ChangeNotifier {
  final StaffRepository _repo;
  StaffProvider(this._repo);

  List<StaffModel> _staff = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  List<StaffModel> get staff => _staff;
  List<StaffModel> get activeStaff =>
      _staff.where((s) => s.status == StaffStatus.active).toList();
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  Future<void> loadStaff({bool force = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _staff = await _repo.getStaff(forceRefresh: force);
    } catch (e) {
      _error = safeErrorMessage(e);
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<StaffModel?> getStaffById(String id) async {
    try {
      return await _repo.getStaffById(id);
    } catch (_) {
      return null;
    }
  }

  Future<List<AvailabilitySlotModel>> getSchedule(String staffId) async {
    try {
      return await _repo.getSchedule(staffId);
    } catch (_) {
      return [];
    }
  }

  Future<bool> updateSchedule(
    String staffId,
    List<AvailabilitySlotModel> schedule,
  ) async {
    try {
      await _repo.updateSchedule(staffId, schedule);
      return true;
    } catch (e) {
      _error = safeErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<List<LeaveModel>> getLeaves(String staffId) async {
    try {
      return await _repo.getLeaves(staffId);
    } catch (_) {
      return [];
    }
  }

  Future<void> addStaff(StaffModel staff) async {
    await _repo.addStaff(staff);
    await loadStaff(force: true);
  }

  Future<void> toggleStatus(String id, StaffStatus status) async {
    await _repo.updateStaffStatus(id, status);
    await loadStaff(force: true);
  }

  Future<void> deleteStaff(String id) async {
    await _repo.deleteStaff(id);
    await loadStaff(force: true);
  }

  Future<void> applyLeave(String staffId, DateTime date, String reason) async {
    await _repo.applyLeave(staffId, date, reason);
  }

  Future<void> inviteStaff({
    required String name,
    required String phone,
  }) async {
    await _repo.inviteStaff(name: name, phone: phone);
    await loadStaff(force: true);
  }
}
