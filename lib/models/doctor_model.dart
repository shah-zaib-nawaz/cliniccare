class DoctorModel {
  final String doctorId;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String specialization;
  final String qualification;
  final int experience;
  final double consultationFee;
  final bool availability;

  const DoctorModel({
    required this.doctorId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.specialization,
    required this.qualification,
    required this.experience,
    required this.consultationFee,
    required this.availability,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map, String id) {
    return DoctorModel(
      doctorId: map['doctorId'] as String? ?? id,
      userId: map['userId'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      specialization: map['specialization'] as String? ?? 'General Physician',
      qualification: map['qualification'] as String? ?? '',
      experience: (map['experience'] as num?)?.toInt() ?? 0,
      consultationFee: (map['consultationFee'] as num?)?.toDouble() ?? 0.0,
      availability: map['availability'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'doctorId': doctorId,
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'specialization': specialization,
      'qualification': qualification,
      'experience': experience,
      'consultationFee': consultationFee,
      'availability': availability,
    };
  }

  DoctorModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? specialization,
    String? qualification,
    int? experience,
    double? consultationFee,
    bool? availability,
  }) {
    return DoctorModel(
      doctorId: doctorId,
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      specialization: specialization ?? this.specialization,
      qualification: qualification ?? this.qualification,
      experience: experience ?? this.experience,
      consultationFee: consultationFee ?? this.consultationFee,
      availability: availability ?? this.availability,
    );
  }
}
