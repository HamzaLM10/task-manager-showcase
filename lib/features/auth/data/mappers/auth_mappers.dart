import '../../domain/entities/tenant.dart';
import '../../domain/entities/user.dart';
import '../models/tenant_model.dart';
import '../models/user_model.dart';

extension PositionModelMapper on PositionModel {
  Position toEntity() => Position(id: id, name: name);
}

extension UserModelMapper on UserModel {
  User toEntity() {
    return User(
      id: id,
      name: name,
      role: UserRole.fromApi(role),
      isActive: isActive,
      professionalTitle: professionalTitle,
      professionalTitleEn: professionalTitleEn,
      email: email,
      avatarUrl: avatarUrl,
      position: position?.toEntity(),
    );
  }
}

extension TenantModelMapper on TenantModel {
  Tenant toEntity() {
    final trialModel = lifecycle.trial;
    final currentModel = lifecycle.subscription?.current;
    return Tenant(
      id: id,
      name: name,
      companyNameEn: companyNameEn,
      slug: slug,
      logoUrl: logoUrl,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      features: features.toSet(),
      allowsWrites: allowsWrites,
      subscriptionExempt: subscriptionExempt,
      lifecycle: TenantLifecycle(
        enrolled: lifecycle.enrolled,
        exempt: lifecycle.exempt,
        status: lifecycle.status,
        trial: trialModel == null
            ? null
            : TrialPeriod(
                startsAt: trialModel.startsAt,
                endsAt: trialModel.endsAt,
              ),
        currentSubscription: currentModel == null
            ? null
            : CurrentSubscription(
                planName: currentModel.planName,
                billingPeriod: currentModel.billingPeriod,
                startsAt: currentModel.startsAt,
                endsAt: currentModel.endsAt,
                graceEndsAt: currentModel.graceEndsAt,
              ),
      ),
    );
  }
}
