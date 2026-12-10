/// Small helpers for reading API JSON.
typedef Json = Map<String, dynamic>;

int asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);
int? asIntOrNull(Object? v) => v == null ? null : asInt(v);
double? asDouble(Object? v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
DateTime? asDate(Object? v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<Json> asList(Object? v) => v is List ? v.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList() : const [];
Json asMap(Object? v) => v is Map ? v.cast<String, dynamic>() : const {};
