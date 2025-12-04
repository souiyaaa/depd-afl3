part of 'model.dart';

class Country extends Equatable {
  final String? country_id;
  final String? country_name;


  const Country({this.country_id, this.country_name});

  factory Country.fromJson(Map<String, dynamic> json) => Country(
    country_id: json['country_id'] as String?,
    country_name: json['country_name'] as String?,
    
  );

  Map<String, dynamic> toJson() => {
    'country_id': country_id,
    'country_name': country_name,
  };

  @override
  List<Object?> get props => [country_id, country_name];
}
