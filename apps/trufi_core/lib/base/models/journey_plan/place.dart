part of 'plan.dart';

class Place extends Equatable {
  static const _name = 'name';
  static const _lat = 'lat';
  static const _lon = 'lon';

  final String name;
  final double lat;
  final double lon;

  const Place({
    this.name = 'Not name',
    required this.lat,
    required this.lon,
  });

  /// Traduce nombres comunes del backend OTP de inglés a español
  String get translatedName {
    // Mapeo de términos comunes en inglés a español
    final translations = <String, String>{
      'Bus boarding': 'Subir al bus',
      'Bus alighting': 'Bajar del bus',
      'Transfer Point': 'Punto de transbordo',
      'boarding': 'Abordaje',
      'alighting': 'Descenso',
      'Walk to': 'Caminar hacia',
      'Transfer at': 'Transbordo en',
      'origin': 'Origen',
      'destination': 'Destino',
    };

    String translatedName = name;
    
    // Reemplazar cada término encontrado
    translations.forEach((english, spanish) {
      translatedName = translatedName.replaceAll(
        RegExp(english, caseSensitive: false),
        spanish,
      );
    });

    return translatedName;
  }
  
  /// Verifica si este es un punto genérico generado por OTP (no una parada real)
  bool get isGenericPoint {
    final genericTerms = [
      'Bus boarding',
      'Bus alighting', 
      'boarding',
      'alighting',
      'Transfer Point',
      'origin',
      'destination',
    ];
    
    return genericTerms.any((term) => 
      name.toLowerCase().contains(term.toLowerCase())
    );
  }

  Map<String, dynamic> toJson() {
    return {
      _name: name,
      _lat: lat,
      _lon: lon,
    };
  }

  factory Place.fromJson(Map<String, dynamic> map) {
    return Place(
      name: map[_name] as String,
      lat: map[_lat] as double,
      lon: map[_lon] as double,
    );
  }

  Place copyWith({
    String? name,
    double? lat,
    double? lon,
  }) {
    return Place(
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
    );
  }

  @override
  List<Object?> get props => [
        name,
        lat,
        lon,
      ];
}
