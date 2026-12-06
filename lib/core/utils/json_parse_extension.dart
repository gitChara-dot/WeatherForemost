extension JsonParsing on Map<String, dynamic> {
  /// Traverses nested maps along [keys] and returns the final value if it
  /// matches type [T], or `null` if any segment is missing, `null`, or has an
  /// unexpected type.
  ///
  /// Always pass a non-nullable type argument (for example `getValue<double>`)
  /// because the return type is already `T?` and `int` to `double` conversion
  /// only matches `double` (not `double?`).
  T? getValue<T>(List<String> keys) {
    Object? head = this;
    for (String key in keys) {
      if (head is Map) {
        head = head[key];
      } else {
        return null;
      }
    }
    // Convert int to double
    if (head != null && T == double) {
      if (head is num) {
        head = head.toDouble();
        return head as T;
      }
      return null;
    }
    return head is T ? head : null;
  }
}
