import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads a required field from a Firestore document map.
///
/// Throws a [FormatException] naming the field when it is missing or has an
/// unexpected type.
T requiredField<T>(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value is T) {
    return value;
  }
  throw FormatException(
    'Required field "$field" is missing or has an invalid type.',
  );
}

/// Reads an optional field from a Firestore document map.
///
/// Returns `null` when the field is missing or explicitly `null`.
T? optionalField<T>(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value == null) {
    return null;
  }
  if (value is T) {
    return value;
  }
  throw FormatException('Field "$field" has an invalid type.');
}

/// Reads a required timestamp field as a local [DateTime].
DateTime requiredTimestamp(Map<String, dynamic> data, String field) {
  return requiredField<Timestamp>(data, field).toDate();
}

/// Reads an optional timestamp field as a local [DateTime].
///
/// Returns `null` for missing fields, including timestamps that are still
/// pending after a `serverTimestamp` write.
DateTime? optionalTimestamp(Map<String, dynamic> data, String field) {
  return optionalField<Timestamp>(data, field)?.toDate();
}
