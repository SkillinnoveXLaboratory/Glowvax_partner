import '../models/bookable_slot_model.dart';
import '../models/earning_model.dart';
import '../models/partner_booking_model.dart';
import '../models/partner_extras_model.dart';
import '../models/partner_model.dart';
import '../models/partner_service_model.dart';
import '../models/review_model.dart';
import '../models/staff_model.dart';
import '../models/tip_record_model.dart';

class ApiMappers {
  ApiMappers._();

  static List<T> parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) mapper,
  ) {
    if (data is! List) return [];
    final results = <T>[];
    for (final item in data) {
      if (item is! Map) continue;
      try {
        results.add(mapper(Map<String, dynamic>.from(item)));
      } catch (_) {
        // Skip one malformed record instead of hiding the entire valid list.
      }
    }
    return results;
  }

  static String? _referenceId(dynamic value) {
    if (value is Map) {
      return value['_id']?.toString() ?? value['id']?.toString();
    }
    return value?.toString();
  }

  static PartnerModel partnerFromJson(Map<String, dynamic> json) {
    final address = json['address'];
    final city = address is Map ? address['city']?.toString() ?? '' : '';
    final categories = json['categories'];
    String category = 'Wellness';
    if (categories is List && categories.isNotEmpty) {
      final first = categories.first;
      category = first is Map
          ? first['name']?.toString() ?? category
          : first.toString();
    }
    final user = json['userId'];
    final ownerName = user is Map
        ? user['name']?.toString() ?? ''
        : json['description']?.toString() ?? 'Partner';
    return PartnerModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? '',
      ownerName: ownerName.isNotEmpty ? ownerName : 'Partner',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      category: category,
      city: city,
      kycStatus: _kycStatus(json['kycStatus']?.toString()),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
    );
  }

  static KycStatus _kycStatus(String? status) {
    switch (status) {
      case 'approved':
        return KycStatus.verified;
      case 'submitted':
      case 'pending':
        return KycStatus.submitted;
      case 'rejected':
        return KycStatus.rejected;
      case 'not_submitted':
        return KycStatus.pending;
      default:
        return KycStatus.pending;
    }
  }

  static PartnerBookingModel bookingFromJson(Map<String, dynamic> json) {
    final user = json['userId'];
    final service = json['serviceId'];
    final partner = json['partnerId'];
    final dateStr = json['date']?.toString() ?? '';
    final timeSlot = json['timeSlot']?.toString() ?? '10:00';
    final date = DateTime.tryParse(dateStr) ?? DateTime.now();
    final parts = timeSlot.split(':');
    final scheduledAt = DateTime(
      date.year,
      date.month,
      date.day,
      int.tryParse(parts.first) ?? 10,
      int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );

    String address = '';
    if (partner is Map && partner['address'] is Map) {
      final a = partner['address'] as Map;
      address = [a['line1'], a['city']].where((e) => e != null).join(', ');
    }
    if (json['notes'] != null) address = json['notes'].toString();

    return PartnerBookingModel(
      id: json['_id']?.toString() ?? '',
      customerName: user is Map
          ? user['name']?.toString() ?? 'Customer'
          : 'Customer',
      customerPhone: user is Map ? user['phone']?.toString() ?? '' : '',
      serviceName: service is Map
          ? service['name']?.toString() ?? 'Service'
          : 'Service',
      packageName: service is Map
          ? '${service['duration'] ?? 60} min'
          : 'Standard',
      scheduledAt: scheduledAt,
      address: address,
      amount:
          (json['amount'] as num?)?.toDouble() ??
          (json['partnerEarning'] as num?)?.toDouble() ??
          0,
      status: _bookingStatus(json['status']?.toString()),
      assignedStaffId: _referenceId(json['staffId']),
      assignedStaffName: json['staffId'] is Map
          ? (json['staffId'] as Map)['name']?.toString()
          : null,
      paymentMethod: json['paymentMethod']?.toString() ?? 'razorpay',
      paymentStatus: json['paymentStatus']?.toString() ?? 'pending',
    );
  }

  static PartnerBookingStatus _bookingStatus(String? status) {
    switch (status) {
      case 'pending':
        return PartnerBookingStatus.pending;
      case 'confirmed':
      case 'accepted':
        return PartnerBookingStatus.accepted;
      case 'in_progress':
        return PartnerBookingStatus.inProgress;
      case 'completed':
        return PartnerBookingStatus.completed;
      case 'cancelled':
      case 'rejected':
      case 'no_show':
        return PartnerBookingStatus.cancelled;
      default:
        return PartnerBookingStatus.pending;
    }
  }

  static StaffModel staffFromJson(Map<String, dynamic> json) {
    final services = json['services'];
    final skills = <String>[];
    if (services is List) {
      for (final s in services) {
        if (s is Map) skills.add(s['name']?.toString() ?? '');
      }
    }
    return StaffModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: 'Staff',
      skills: skills.where((s) => s.isNotEmpty).toList(),
      status: json['isActive'] == false
          ? StaffStatus.inactive
          : StaffStatus.active,
      rating: 0,
      completedJobs: 0,
    );
  }

  static PartnerServiceModel serviceFromJson(Map<String, dynamic> json) {
    final category = json['categoryId'];
    return PartnerServiceModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: category is Map
          ? category['name']?.toString() ?? 'Service'
          : 'Service',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      durationMinutes: (json['duration'] as num?)?.toInt() ?? 60,
      isActive: json['isActive'] != false,
      bookingsCount: 0,
    );
  }

  static EarningModel earningFromJson(Map<String, dynamic> json) {
    final typeStr = json['type']?.toString() ?? 'credit';
    final amount = (json['amount'] as num?)?.toDouble() ?? 0;
    return EarningModel(
      id: json['_id']?.toString() ?? '',
      title: json['description']?.toString() ?? 'Transaction',
      description: json['reference']?.toString() ?? typeStr,
      amount: typeStr == 'debit' ? -amount.abs() : amount,
      type: _earningType(json['description']?.toString() ?? typeStr),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static EarningType _earningType(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('tip')) return EarningType.tip;
    if (lower.contains('payout')) return EarningType.payout;
    if (lower.contains('bonus')) return EarningType.bonus;
    return EarningType.booking;
  }

  static TipRecordModel tipRecordFromJson(Map<String, dynamic> json) {
    final amount =
        (json['tipAmount'] as num?)?.toDouble() ??
        (json['amount'] as num?)?.toDouble() ??
        0;
    return TipRecordModel(
      id: json['_id']?.toString() ?? '',
      transactionId:
          json['transactionId']?.toString() ?? json['_id']?.toString() ?? '',
      amount: amount,
      createdAt:
          DateTime.tryParse(
            json['date']?.toString() ?? json['createdAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
      description: json['description']?.toString() ?? 'Customer tip received',
      type: json['type']?.toString() ?? 'direct_tip',
    );
  }

  static DashboardStatsModel dashboardFromAnalytics(
    Map<String, dynamic> analytics,
  ) {
    final revenue = analytics['revenue'] as Map<String, dynamic>? ?? {};
    final reviews = analytics['reviews'] as Map<String, dynamic>? ?? {};
    final earnings = (revenue['earnings'] as num?)?.toDouble() ?? 0;
    return DashboardStatsModel(
      todayEarnings: earnings,
      weekEarnings: earnings,
      monthEarnings: (revenue['total'] as num?)?.toDouble() ?? earnings,
      pendingBookings: _pendingFromAnalytics(analytics),
      todayBookings: _todayBookingsFromAnalytics(analytics),
      activeStaff: _activeStaffFromAnalytics(analytics),
      avgRating: (reviews['avgRating'] as num?)?.toDouble() ?? 0,
    );
  }

  static int _pendingFromAnalytics(Map<String, dynamic> analytics) {
    final list = analytics['bookingsByStatus'];
    if (list is! List) return 0;
    var pending = 0;
    for (final item in list) {
      if (item is! Map) continue;
      final status =
          item['status']?.toString().toLowerCase() ??
          item['_id']?.toString().toLowerCase() ??
          '';
      final count = (item['count'] as num?)?.toInt() ?? 0;
      if (status == 'pending') pending += count;
    }
    return pending;
  }

  static int _todayBookingsFromAnalytics(Map<String, dynamic> analytics) {
    final list = analytics['bookingsByStatus'];
    if (list is! List) return 0;
    var total = 0;
    for (final item in list) {
      if (item is! Map) continue;
      total += (item['count'] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  static int _activeStaffFromAnalytics(Map<String, dynamic> analytics) {
    final staff = analytics['staff'];
    if (staff is Map) {
      return (staff['active'] as num?)?.toInt() ??
          (staff['total'] as num?)?.toInt() ??
          0;
    }
    return (analytics['activeStaff'] as num?)?.toInt() ?? 0;
  }

  static ReviewModel reviewFromJson(Map<String, dynamic> json) {
    final user = json['userId'];
    final reply = json['reply'];
    return ReviewModel(
      id: json['_id']?.toString() ?? '',
      userName: user is Map ? user['name']?.toString() ?? 'User' : 'User',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      bookingId: _referenceId(json['bookingId']),
      replyText: reply is Map ? reply['text']?.toString() : null,
      replyAt: reply is Map
          ? DateTime.tryParse(reply['repliedAt']?.toString() ?? '')
          : null,
    );
  }

  static AvailabilitySlotModel availabilityFromJson(
    Map<String, dynamic> json,
  ) => AvailabilitySlotModel(
    day: json['day']?.toString() ?? 'mon',
    startTime: json['startTime']?.toString() ?? '09:00',
    endTime: json['endTime']?.toString() ?? '18:00',
    isAvailable: json['isAvailable'] != false && json['isOff'] != true,
  );

  static List<BookableSlotModel> bookableSlotsFromApi(dynamic data) {
    if (data is! List) return [];
    final slots = <BookableSlotModel>[];
    for (var i = 0; i < data.length; i++) {
      final item = data[i];
      String? timeStr;
      var available = true;
      if (item is String) {
        timeStr = item;
      } else if (item is Map) {
        timeStr =
            item['timeSlot']?.toString() ??
            item['time']?.toString() ??
            item['startTime']?.toString() ??
            item['slot']?.toString();
        available = item['isAvailable'] != false && item['available'] != false;
      }
      if (timeStr == null || !timeStr.contains(':')) continue;
      final parts = timeStr.split(':');
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      slots.add(
        BookableSlotModel(
          id: 'slot_${i}_$timeStr',
          time:
              '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
          label: _formatTimeLabel(hour, minute),
          isAvailable: available,
        ),
      );
    }
    return slots;
  }

  static String _formatTimeLabel(int hour, int minute) {
    final mm = minute.toString().padLeft(2, '0');
    if (hour < 12) return '${hour == 0 ? 12 : hour}:$mm AM';
    if (hour == 12) return '12:$mm PM';
    return '${hour - 12}:$mm PM';
  }

  static LeaveModel leaveFromJson(Map<String, dynamic> json) => LeaveModel(
    id: json['_id']?.toString() ?? '',
    date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    reason: json['reason']?.toString() ?? '',
    status: json['status']?.toString() ?? 'pending',
  );
}
