/// Helper functions for safely parsing JSON values
/// Handles cases where numeric values may come as either int or String
library;

/// Safely parse an int from JSON (handles both int and String)
int parseJsonInt(dynamic value) {
  if (value == null) throw ArgumentError('Value cannot be null');
  if (value is int) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw ArgumentError('Cannot parse int from: $value');
}

/// Safely parse a nullable int from JSON (handles both int and String)
int? parseJsonIntNullable(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}


