import '../../domain/entities/password_recovery.dart';
import '../models/password_recovery_models.dart';

extension RecoveryOptionModelMapper on RecoveryOptionModel {
  RecoveryOption toEntity() {
    return RecoveryOption(
      id: id,
      channel: RecoveryChannel.fromApi(channel),
      masked: masked,
    );
  }
}

extension RecoveryOptionsModelMapper on RecoveryOptionsModel {
  RecoveryOptions toEntity() {
    return RecoveryOptions(
      token: token,
      options: options.map((option) => option.toEntity()).toList(),
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }
}
