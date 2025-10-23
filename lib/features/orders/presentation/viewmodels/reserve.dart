import 'package:cloud_firestore/cloud_firestore.dart';

class Reserve {
  final String id;

  final String customer;
  final String phone;
  final DateTime pickupAt;
  final int price;
  final String thumbUrl;

  // 선택 필드
  final String size;
  final String flavor;
  final String design;
  final String lettering;
  final String notes;
  final String status;

  const Reserve({
    this.id = '', // ← id는 기본값 빈 문자열
    required this.customer,
    required this.phone,
    required this.pickupAt,
    required this.price,
    required this.thumbUrl,
    this.size = '-',
    this.flavor = '-',
    this.design = '',
    this.lettering = '',
    this.notes = '',
    this.status = 'pending',
  });

  /// ---- Firestore 역직렬화 ----
  factory Reserve.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Reserve(
      id: doc.id,
      customer:
          (data['summary']?['customerName'] ?? data['customer'] ?? '')
              as String,
      phone: (data['summary']?['contact'] ?? data['phone'] ?? '') as String,
      pickupAt:
          _readDate(data['pickupAt']) ??
          _readDate(data['updatedAt']) ??
          DateTime.now(),
      price: ((data['summary']?['budget'] ?? data['price'] ?? 0) as num)
          .toInt(),
      thumbUrl: (data['thumbUrl'] ?? 'assets/images/cake1.jpeg') as String,
      size: (data['summary']?['size'] ?? data['size'] ?? '-') as String,
      flavor: (data['summary']?['flavor'] ?? data['flavor'] ?? '-') as String,
      design: (data['design'] ?? '-') as String,
      lettering:
          (data['summary']?['notes'] ?? data['lettering'] ?? '-') as String,
      notes: (data['notes'] ?? '-') as String,
      status: (data['status'] ?? 'pending') as String,
    );
  }

  /// ---- Firestore 직렬화 ----
  Map<String, dynamic> toMap() => {
    // id는 보통 문서 키로 사용하니 컬렉션 필드에 굳이 저장 안 함
    'customer': customer,
    'phone': phone,
    'pickupAt': Timestamp.fromDate(pickupAt),
    'price': price,
    'thumbUrl': thumbUrl,
    'size': size,
    'flavor': flavor,
    'design': design,
    'lettering': lettering,
    'notes': notes,
    'status': status,
  };

  Reserve copyWith({
    String? id,
    String? customer,
    String? phone,
    DateTime? pickupAt,
    int? price,
    String? thumbUrl,
    String? size,
    String? flavor,
    String? design,
    String? lettering,
    String? notes,
    String? status,
  }) {
    return Reserve(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      phone: phone ?? this.phone,
      pickupAt: pickupAt ?? this.pickupAt,
      price: price ?? this.price,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      size: size ?? this.size,
      flavor: flavor ?? this.flavor,
      design: design ?? this.design,
      lettering: lettering ?? this.lettering,
      notes: notes ?? this.notes,
      status: status ?? this.status,
    );
  }

  static DateTime? _readDate(dynamic v) {
    if (v == null) return null;
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return null; // 필요하면 String 파싱 추가
  }
}
