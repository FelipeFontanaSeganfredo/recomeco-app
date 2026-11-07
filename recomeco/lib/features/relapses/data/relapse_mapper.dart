import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_fields.dart';
import '../domain/relapse.dart';

class RelapseMapper {
  const RelapseMapper._();

  static Relapse fromFirestore(String id, Map<String, dynamic> data) {
    return Relapse(
      id: id,
      occurredAt: requiredTimestamp(data, 'occurredAt'),
      cigarettesSmoked: requiredField<int>(data, 'cigarettesSmoked'),
      trigger: optionalField<String>(data, 'trigger'),
      note: optionalField<String>(data, 'note'),
      createdAt: optionalTimestamp(data, 'createdAt'),
      updatedAt: optionalTimestamp(data, 'updatedAt'),
    );
  }

  static Map<String, dynamic> toFirestore(Relapse relapse) {
    return {
      'occurredAt': Timestamp.fromDate(relapse.occurredAt),
      'cigarettesSmoked': relapse.cigarettesSmoked,
      if (relapse.trigger != null) 'trigger': relapse.trigger,
      if (relapse.note != null) 'note': relapse.note,
    };
  }
}
