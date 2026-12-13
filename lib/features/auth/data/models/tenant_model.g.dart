// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tenant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrialModel _$TrialModelFromJson(Map<String, dynamic> json) => TrialModel(
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
);

SubscriptionPeriodModel _$SubscriptionPeriodModelFromJson(
  Map<String, dynamic> json,
) => SubscriptionPeriodModel(
  planName: json['plan_name'] as String,
  billingPeriod: json['billing_period'] as String,
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  graceEndsAt: DateTime.parse(json['grace_ends_at'] as String),
);

SubscriptionSummaryModel _$SubscriptionSummaryModelFromJson(
  Map<String, dynamic> json,
) => SubscriptionSummaryModel(
  current: json['current'] == null
      ? null
      : SubscriptionPeriodModel.fromJson(
          json['current'] as Map<String, dynamic>,
        ),
);

TenantLifecycleModel _$TenantLifecycleModelFromJson(
  Map<String, dynamic> json,
) => TenantLifecycleModel(
  enrolled: json['enrolled'] as bool,
  exempt: json['exempt'] as bool,
  status: json['status'] as String,
  trial: json['trial'] == null
      ? null
      : TrialModel.fromJson(json['trial'] as Map<String, dynamic>),
  subscription: json['subscription'] == null
      ? null
      : SubscriptionSummaryModel.fromJson(
          json['subscription'] as Map<String, dynamic>,
        ),
);

TenantModel _$TenantModelFromJson(Map<String, dynamic> json) => TenantModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  features: (json['features'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  allowsWrites: json['allows_writes'] as bool,
  subscriptionExempt: json['subscription_exempt'] as bool,
  lifecycle: TenantLifecycleModel.fromJson(
    json['lifecycle'] as Map<String, dynamic>,
  ),
  companyNameEn: json['company_name_en'] as String?,
  slug: json['slug'] as String?,
  logoUrl: json['logo_url'] as String?,
  primaryColor: json['primary_color'] as String?,
  secondaryColor: json['secondary_color'] as String?,
);
