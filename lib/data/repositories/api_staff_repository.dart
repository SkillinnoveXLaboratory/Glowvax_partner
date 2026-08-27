import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/token_storage.dart';
import '../mappers/api_mappers.dart';
import '../models/partner_extras_model.dart';
import '../models/staff_model.dart';
import 'staff_repository.dart';

class ApiStaffRepository implements StaffRepository {
  final ApiClient _client;
  final TokenStorage _tokenStorage;

  ApiStaffRepository({required ApiClient client, required TokenStorage tokenStorage})
      : _client = client,
        _tokenStorage = tokenStorage;

  Future<String> _partnerId() async {
    final id = await _tokenStorage.getPartnerId();
    if (id == null || id.isEmpty) throw ApiException('Partner ID not set');
    return id;
  }

  @override
  Future<List<StaffModel>> getStaff({bool forceRefresh = false}) async {
    AppLogger.state('StaffRepository', 'getStaff');
    final partnerId = await _partnerId();
    final response = await _client.get(
      ApiConstants.staffPartner(partnerId),
      auth: true,
      forceRefresh: forceRefresh,
    );
    return ApiMappers.parseList(response['data'], ApiMappers.staffFromJson);
  }

  @override
  Future<StaffModel> getStaffById(String staffId) async {
    final partnerId = await _partnerId();
    final response = await _client.get(ApiConstants.staffMember(partnerId, staffId), auth: true);
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) throw ApiException('Staff not found');
    return ApiMappers.staffFromJson(data);
  }

  @override
  Future<StaffModel> addStaff(StaffModel staff) async {
    AppLogger.state('StaffRepository', 'addStaff', data: {'name': staff.name});
    final partnerId = await _partnerId();
    final response = await _client.post(
      ApiConstants.staffPartner(partnerId),
      body: {'name': staff.name, 'phone': staff.phone},
      auth: true,
    );
    final data = response['data'] as Map<String, dynamic>?;
    return data != null ? ApiMappers.staffFromJson(data) : staff;
  }

  @override
  Future<StaffModel> updateStaff(String staffId, {String? name, bool? isActive}) async {
    final partnerId = await _partnerId();
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (isActive != null) body['isActive'] = isActive;
    final response = await _client.put(ApiConstants.staffMember(partnerId, staffId), body: body, auth: true);
    final data = response['data'] as Map<String, dynamic>?;
    if (data == null) throw ApiException('Update failed');
    return ApiMappers.staffFromJson(data);
  }

  @override
  Future<void> deleteStaff(String staffId) async {
    AppLogger.state('StaffRepository', 'deleteStaff', data: {'id': staffId});
    final partnerId = await _partnerId();
    await _client.delete(ApiConstants.staffMember(partnerId, staffId), auth: true);
  }

  @override
  Future<void> updateStaffStatus(String id, StaffStatus status) async {
    await updateStaff(id, isActive: status == StaffStatus.active);
  }

  @override
  Future<List<AvailabilitySlotModel>> getSchedule(String staffId) async {
    final partnerId = await _partnerId();
    final response = await _client.get(ApiConstants.staffSchedule(partnerId, staffId), auth: true);
    return ApiMappers.parseList(response['data'], ApiMappers.availabilityFromJson);
  }

  @override
  Future<List<AvailabilitySlotModel>> updateSchedule(String staffId, List<AvailabilitySlotModel> schedule) async {
    final partnerId = await _partnerId();
    final body = schedule.map((s) => s.toJson()).toList();
    final response = await _client.put(ApiConstants.staffSchedule(partnerId, staffId), body: body, auth: true);
    return ApiMappers.parseList(response['data'], ApiMappers.availabilityFromJson);
  }

  @override
  Future<List<LeaveModel>> getLeaves(String staffId) async {
    final partnerId = await _partnerId();
    final response = await _client.get(ApiConstants.staffLeaves(partnerId, staffId), auth: true);
    return ApiMappers.parseList(response['data'], ApiMappers.leaveFromJson);
  }

  @override
  Future<void> applyLeave(String staffId, DateTime date, String reason) async {
    final partnerId = await _partnerId();
    await _client.post(
      ApiConstants.staffLeaves(partnerId, staffId),
      body: {
        'date': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'reason': reason,
      },
      auth: true,
    );
  }

  @override
  Future<void> inviteStaff({required String name, required String phone}) async {
    AppLogger.state('StaffRepository', 'inviteStaff', data: {'phone': phone});
    await _client.post(ApiConstants.staffInvite, body: {'name': name, 'phone': phone}, auth: true);
  }
}
