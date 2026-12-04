class UserProfile {
  String name;
  String email;
  String phone;
  String neighborhood;
  String street;
  bool isVerified;
  int yearsActive;
  int reportsSubmitted;
  int reportsResolved;
  int pollsVoted;
  bool notifyUrgent;
  bool notifyPolls;
  bool notifyMyReports;
  String? avatarPath;

  UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.neighborhood,
    required this.street,
    this.isVerified = true,
    this.yearsActive = 2,
    this.reportsSubmitted = 7,
    this.reportsResolved = 5,
    this.pollsVoted = 14,
    this.notifyUrgent = true,
    this.notifyPolls = true,
    this.notifyMyReports = true,
    this.avatarPath,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? neighborhood,
    String? street,
    bool? isVerified,
    int? yearsActive,
    int? reportsSubmitted,
    int? reportsResolved,
    int? pollsVoted,
    bool? notifyUrgent,
    bool? notifyPolls,
    bool? notifyMyReports,
    String? avatarPath,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      neighborhood: neighborhood ?? this.neighborhood,
      street: street ?? this.street,
      isVerified: isVerified ?? this.isVerified,
      yearsActive: yearsActive ?? this.yearsActive,
      reportsSubmitted: reportsSubmitted ?? this.reportsSubmitted,
      reportsResolved: reportsResolved ?? this.reportsResolved,
      pollsVoted: pollsVoted ?? this.pollsVoted,
      notifyUrgent: notifyUrgent ?? this.notifyUrgent,
      notifyPolls: notifyPolls ?? this.notifyPolls,
      notifyMyReports: notifyMyReports ?? this.notifyMyReports,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}
