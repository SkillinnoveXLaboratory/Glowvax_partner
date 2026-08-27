import '../models/partner_extras_model.dart';
import '../models/staff_model.dart';

abstract class StaffRepository {
  Future<List<StaffModel>> getStaff({bool forceRefresh = false});
  Future<StaffModel> getStaffById(String staffId);
  Future<StaffModel> addStaff(StaffModel staff);
  Future<StaffModel> updateStaff(String staffId, {String? name, bool? isActive});
  Future<void> deleteStaff(String staffId);
  Future<void> updateStaffStatus(String id, StaffStatus status);
  Future<List<AvailabilitySlotModel>> getSchedule(String staffId);
  Future<List<AvailabilitySlotModel>> updateSchedule(String staffId, List<AvailabilitySlotModel> schedule);
  Future<List<LeaveModel>> getLeaves(String staffId);
  Future<void> applyLeave(String staffId, DateTime date, String reason);
  Future<void> inviteStaff({required String name, required String phone});
}
