/// Returns [name] if free, else "base (1).ext", "base (2).ext", ...
/// Comparison is case-insensitive.
String generateUniqueName(String name, Iterable<String> existingNames) {
  final taken = existingNames.map((e) => e.trim().toLowerCase()).toSet();
  if (!taken.contains(name.trim().toLowerCase())) return name;

  final dot = name.lastIndexOf('.');
  final hasExt = dot > 0;
  var base = hasExt ? name.substring(0, dot) : name;
  final ext = hasExt ? name.substring(dot) : '';

  // "Report (1)" -> "Report" so we don't produce "Report (1) (1)"
  base = base.replaceFirst(RegExp(r'\s\(\d+\)$'), '');

  var i = 1;
  while (taken.contains('$base ($i)$ext'.toLowerCase())) {
    i++;
  }
  return '$base ($i)$ext';
}
