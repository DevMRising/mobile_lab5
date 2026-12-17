class City {
  City.fromJson(this.json)
    : id = json['id'] as int,
      name = json['name'] as String,
      latitude = json['latitude'] as num,
      longitude = json['longitude'] as num,
      region = json['admin1'] as String?,
      country = json['country'] as String?;

  final Map<String, dynamic> json;
  final int id;
  final String name;
  final num latitude;
  final num longitude;
  final String? region;
  final String? country;

  String get location => {region, country}.whereType<String>().join(', ');
}
