class Doctor {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String specialty;
  final String qualification;
  final int experienceYears;
  final double consultationFee;
  final String? profileImage;
  final String? bio;
  final List<String>? languages;
  final String? hospitalAffiliation;
  final String? licenseNumber;
  final double rating;
  final int totalConsultations;
  final int totalReviews;
  final bool isAvailable;
  final bool isVerified;
  final DateTime createdAt;

  Doctor({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.specialty,
    required this.qualification,
    required this.experienceYears,
    required this.consultationFee,
    this.profileImage,
    this.bio,
    this.languages,
    this.hospitalAffiliation,
    this.licenseNumber,
    this.rating = 0.0,
    this.totalConsultations = 0,
    this.totalReviews = 0,
    this.isAvailable = true,
    this.isVerified = false,
    required this.createdAt,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      specialty: json['specialty'] as String,
      qualification: json['qualification'] as String,
      experienceYears: json['experience_years'] as int,
      consultationFee: (json['consultation_fee'] as num).toDouble(),
      profileImage: json['profile_image'] as String?,
      bio: json['bio'] as String?,
      languages: json['languages'] != null
          ? List<String>.from(json['languages'] as List)
          : null,
      hospitalAffiliation: json['hospital_affiliation'] as String?,
      licenseNumber: json['license_number'] as String?,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : 0.0,
      totalConsultations: json['total_consultations'] as int? ?? 0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      isAvailable: json['is_available'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'specialty': specialty,
      'qualification': qualification,
      'experience_years': experienceYears,
      'consultation_fee': consultationFee,
      'profile_image': profileImage,
      'bio': bio,
      'languages': languages,
      'hospital_affiliation': hospitalAffiliation,
      'license_number': licenseNumber,
      'rating': rating,
      'total_consultations': totalConsultations,
      'total_reviews': totalReviews,
      'is_available': isAvailable,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get languagesDisplay => languages?.join(', ') ?? 'Not specified';

  String get experienceDisplay => '$experienceYears+ years experience';

  String get feeDisplay => '₹${consultationFee.toStringAsFixed(0)}';

  String get ratingDisplay => rating.toStringAsFixed(1);
}
