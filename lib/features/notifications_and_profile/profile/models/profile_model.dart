class ProfileModel {
  final String name;
  final String email;
  final DateTime memberSince;
  final bool queueAlerts;
  final bool ticketAlerts;
  final bool appointmentReminders;

  const ProfileModel({
    required this.name,
    required this.email,
    required this.memberSince,
    this.queueAlerts = true,
    this.ticketAlerts = true,
    this.appointmentReminders = true,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0];
    return '${parts.first[0]} ${parts.last[0]}';
  }

  ProfileModel copyWith({
    bool? queueAlerts,
    bool? ticketAlerts,
    bool? appointmentReminders,
  }) {
    return ProfileModel(
      name: name,
      email: email,
      memberSince: memberSince,
      queueAlerts: queueAlerts ?? this.queueAlerts,
      ticketAlerts: ticketAlerts ?? this.ticketAlerts,
      appointmentReminders: appointmentReminders ?? this.appointmentReminders,
    );
  }
}
