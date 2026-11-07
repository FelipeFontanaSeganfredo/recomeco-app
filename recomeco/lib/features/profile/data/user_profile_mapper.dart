import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_fields.dart';
import '../domain/user_profile.dart';

class UserProfileMapper {
  const UserProfileMapper._();

  static UserProfile fromFirestore(String id, Map<String, dynamic> data) {
    return UserProfile(
      uid: id,
      displayName: requiredField<String>(data, 'displayName'),
      email: requiredField<String>(data, 'email'),
      quitDate: optionalTimestamp(data, 'quitDate'),
      cigarettesPerDay: optionalField<int>(data, 'cigarettesPerDay'),
      cigarettesPerPack: optionalField<int>(data, 'cigarettesPerPack'),
      pricePerPack: optionalField<num>(data, 'pricePerPack')?.toDouble(),
      createdAt: optionalTimestamp(data, 'createdAt'),
      updatedAt: optionalTimestamp(data, 'updatedAt'),
    );
  }

  static Map<String, dynamic> toFirestore(UserProfile profile) {
    return {
      'displayName': profile.displayName,
      'email': profile.email,
      if (profile.quitDate != null)
        'quitDate': Timestamp.fromDate(profile.quitDate!),
      if (profile.cigarettesPerDay != null)
        'cigarettesPerDay': profile.cigarettesPerDay,
      if (profile.cigarettesPerPack != null)
        'cigarettesPerPack': profile.cigarettesPerPack,
      if (profile.pricePerPack != null) 'pricePerPack': profile.pricePerPack,
    };
  }
}
