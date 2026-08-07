class Vehicle {
  final String name;
  final String model;
  final String ignition;
  final String carburetor;
  final int year;
  final String notes;
  
  final bool oilChecked;
  final bool sparkChecked;
  final bool chainChecked;
  final bool carbChecked;

  // NEU: Die beiden Kilometer-Felder (Standardmäßig auf 0)
  final int currentKm;
  final int lastServiceKm;

  Vehicle({
    required this.name,
    required this.model,
    required this.ignition,
    required this.carburetor,
    required this.year,
    this.notes = '',
    this.oilChecked = false,
    this.sparkChecked = false,
    this.chainChecked = false,
    this.carbChecked = false,
    this.currentKm = 0,       // NEU
    this.lastServiceKm = 0,   // NEU
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      name: json['name'] ?? '',
      model: json['model'] ?? '',
      ignition: json['ignition'] ?? '',
      carburetor: json['carburetor'] ?? '',
      year: json['year'] ?? 0,
      notes: json['notes'] ?? '',
      oilChecked: json['oilChecked'] ?? false,
      sparkChecked: json['sparkChecked'] ?? false,
      chainChecked: json['chainChecked'] ?? false,
      carbChecked: json['carbChecked'] ?? false,
      currentKm: json['currentKm'] ?? 0,             // NEU
      lastServiceKm: json['lastServiceKm'] ?? 0,     // NEU
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'model': model,
      'ignition': ignition,
      'carburetor': carburetor,
      'year': year,
      'notes': notes,
      'oilChecked': oilChecked,
      'sparkChecked': sparkChecked,
      'chainChecked': chainChecked,
      'carbChecked': carbChecked,
      'currentKm': currentKm,             // NEU
      'lastServiceKm': lastServiceKm,     // NEU
    };
  }

  Vehicle copyWith({
    String? notes,
    bool? oilChecked,
    bool? sparkChecked,
    bool? chainChecked,
    bool? carbChecked,
    int? currentKm,       // NEU
    int? lastServiceKm,   // NEU
  }) {
    return Vehicle(
      name: name,
      model: model,
      ignition: ignition,
      carburetor: carburetor,
      year: year,
      notes: notes ?? this.notes,
      oilChecked: oilChecked ?? this.oilChecked,
      sparkChecked: sparkChecked ?? this.sparkChecked,
      chainChecked: chainChecked ?? this.chainChecked,
      carbChecked: carbChecked ?? this.carbChecked,
      currentKm: currentKm ?? this.currentKm,             // NEU
      lastServiceKm: lastServiceKm ?? this.lastServiceKm, // NEU
    );
  }
}
