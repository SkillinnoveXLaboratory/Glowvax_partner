enum PartnerBookingStatus { pending, accepted, inProgress, completed, cancelled }

extension PartnerBookingStatusX on PartnerBookingStatus {
  String get label {
    switch (this) {
      case PartnerBookingStatus.pending: return 'Pending';
      case PartnerBookingStatus.accepted: return 'Accepted';
      case PartnerBookingStatus.inProgress: return 'In Progress';
      case PartnerBookingStatus.completed: return 'Completed';
      case PartnerBookingStatus.cancelled: return 'Cancelled';
    }
  }
}

class PartnerBookingModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final String serviceName;
  final String packageName;
  final DateTime scheduledAt;
  final String address;
  final double amount;
  final PartnerBookingStatus status;
  final String? assignedStaffId;
  final String? assignedStaffName;
  final String paymentMethod;
  final String paymentStatus;

  const PartnerBookingModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.serviceName,
    required this.packageName,
    required this.scheduledAt,
    required this.address,
    required this.amount,
    required this.status,
    this.assignedStaffId,
    this.assignedStaffName,
    this.paymentMethod = 'razorpay',
    this.paymentStatus = 'pending',
  });

  bool get isPaid => paymentStatus == 'paid';

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'cash':
        return 'Cash at salon';
      case 'wallet':
        return 'Wallet';
      default:
        return 'Online (Razorpay)';
    }
  }

  String get paymentStatusLabel {
    if (isPaid) return 'Paid';
    if (paymentMethod == 'cash') return 'Pay at salon';
    return 'Payment pending';
  }

  PartnerBookingModel copyWith({
    PartnerBookingStatus? status,
    String? assignedStaffId,
    String? assignedStaffName,
  }) {
    return PartnerBookingModel(
      id: id,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceName: serviceName,
      packageName: packageName,
      scheduledAt: scheduledAt,
      address: address,
      amount: amount,
      status: status ?? this.status,
      assignedStaffId: assignedStaffId ?? this.assignedStaffId,
      assignedStaffName: assignedStaffName ?? this.assignedStaffName,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
    );
  }
}
