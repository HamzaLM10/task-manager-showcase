import 'package:json_annotation/json_annotation.dart';

part 'tenant_model.g.dart';

@JsonSerializable(createToJson: false)
class TrialModel {
  const TrialModel({required this.startsAt, required this.endsAt});

  factory TrialModel.fromJson(Map<String, dynamic> json) =>
      _$TrialModelFromJson(json);

  @JsonKey(name: 'starts_at')
  final DateTime startsAt;
  @JsonKey(name: 'ends_at')
  final DateTime endsAt;
}

@JsonSerializable(createToJson: false)
class SubscriptionPeriodModel {
  const SubscriptionPeriodModel({
    required this.planName,
    required this.billingPeriod,
    required this.startsAt,
    required this.endsAt,
    required this.graceEndsAt,
  });

  factory SubscriptionPeriodModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPeriodModelFromJson(json);

  @JsonKey(name: 'plan_name')
  final String planName;
  @JsonKey(name: 'billing_period')
  final String billingPeriod;
  @JsonKey(name: 'starts_at')
  final DateTime startsAt;
  @JsonKey(name: 'ends_at')
  final DateTime endsAt;
  @JsonKey(name: 'grace_ends_at')
  final DateTime graceEndsAt;
}

@JsonSerializable(createToJson: false)
class SubscriptionSummaryModel {
  const SubscriptionSummaryModel({this.current});

  factory SubscriptionSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionSummaryModelFromJson(json);

  final SubscriptionPeriodModel? current;
}

@JsonSerializable(createToJson: false)
class TenantLifecycleModel {
  const TenantLifecycleModel({
    required this.enrolled,
    required this.exempt,
    required this.status,
    this.trial,
    this.subscription,
  });

  factory TenantLifecycleModel.fromJson(Map<String, dynamic> json) =>
      _$TenantLifecycleModelFromJson(json);

  final bool enrolled;
  final bool exempt;
  final String status;
  final TrialModel? trial;
  final SubscriptionSummaryModel? subscription;
}

@JsonSerializable(createToJson: false)
class TenantModel {
  const TenantModel({
    required this.id,
    required this.name,
    required this.features,
    required this.allowsWrites,
    required this.subscriptionExempt,
    required this.lifecycle,
    this.companyNameEn,
    this.slug,
    this.logoUrl,
    this.primaryColor,
    this.secondaryColor,
  });

  factory TenantModel.fromJson(Map<String, dynamic> json) =>
      _$TenantModelFromJson(json);

  final int id;
  final String name;
  @JsonKey(name: 'company_name_en')
  final String? companyNameEn;
  final String? slug;
  @JsonKey(name: 'logo_url')
  final String? logoUrl;
  @JsonKey(name: 'primary_color')
  final String? primaryColor;
  @JsonKey(name: 'secondary_color')
  final String? secondaryColor;
  final List<String> features;
  @JsonKey(name: 'allows_writes')
  final bool allowsWrites;
  @JsonKey(name: 'subscription_exempt')
  final bool subscriptionExempt;
  final TenantLifecycleModel lifecycle;
}
