import '../../../core/data/firestore_fields.dart';
import '../domain/daily_log.dart';

class DailyLogMapper {
  const DailyLogMapper._();

  static DailyLog fromFirestore(String id, Map<String, dynamic> data) {
    return DailyLog(
      date: requiredField<String>(data, 'date'),
      cigarettesSmoked: requiredField<int>(data, 'cigarettesSmoked'),
      cravingLevel: optionalField<int>(data, 'cravingLevel'),
      note: optionalField<String>(data, 'note'),
      createdAt: optionalTimestamp(data, 'createdAt'),
      updatedAt: optionalTimestamp(data, 'updatedAt'),
    );
  }

  static Map<String, dynamic> toFirestore(DailyLog log) {
    return {
      'date': log.date,
      'cigarettesSmoked': log.cigarettesSmoked,
      if (log.cravingLevel != null) 'cravingLevel': log.cravingLevel,
      if (log.note != null) 'note': log.note,
    };
  }
}
