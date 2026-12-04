class EmergencyContact {
  final String id;
  final String name;
  final String category; // 'Emergência Vital', 'Serviços Públicos', 'Saúde & Comunidade'
  final String number;
  final String description;
  final String schedule;
  final bool isVital;
  final String iconName;

  EmergencyContact({
    required this.id,
    required this.name,
    required this.category,
    required this.number,
    required this.description,
    required this.schedule,
    this.isVital = false,
    required this.iconName,
  });
}
