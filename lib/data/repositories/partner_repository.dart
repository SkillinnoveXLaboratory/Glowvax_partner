import '../models/bookable_slot_model.dart';
import '../models/partner_extras_model.dart';
import '../models/tip_record_model.dart';

abstract class PartnerRepository {
  Future<List<AvailabilitySlotModel>> getAvailability();
  Future<List<AvailabilitySlotModel>> updateAvailability(
    List<AvailabilitySlotModel> slots,
  );
  Future<List<BookableSlotModel>> getBookableSlots(DateTime date);
  Future<void> blockSlot({
    required String date,
    required String startTime,
    required String endTime,
  });
  Future<List<String>> getGallery();
  Future<PartnerStatsModel> getStats();
  Future<List<TipRecordModel>> getTips();
}
