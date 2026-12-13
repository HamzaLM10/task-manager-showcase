import 'package:equatable/equatable.dart';

class TrialPeriod extends Equatable {
  const TrialPeriod({required this.startsAt, required this.endsAt});

  final DateTime startsAt;
  final DateTime endsAt;

  @override
  List<Object?> get props => [startsAt, endsAt];
}

class CurrentSubscription extends Equatable {
  const CurrentSubscription({
    required this.planName,
    required this.billingPeriod,
    required this.startsAt,
    required this.endsAt,
    required this.graceEndsAt,
  });

  final String planName;
  final String billingPeriod;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime graceEndsAt;

  @override
  List<Object?> get props => [
        planName,
        billingPeriod,
        startsAt,
        endsAt,
        graceEndsAt,
      ];
}

class TenantLifecycle extends Equatable {
  const TenantLifecycle({
    required this.enrolled,
    required this.exempt,
    required this.status,
    this.trial,
    this.currentSubscription,
  });

  final bool enrolled;
  final bool exempt;
  final String status;
  final TrialPeriod? trial;
  final CurrentSubscription? currentSubscription;

  @override
  List<Object?> get props => [
        enrolled,
        exempt,
        status,
        trial,
        currentSubscription,
      ];
}

class Tenant extends Equatable {
  const Tenant({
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

  final int id;
  final String name;
  final String? companyNameEn;
  final String? slug;
  final String? logoUrl;
  final String? primaryColor;
  final String? secondaryColor;
  final Set<String> features;
  final bool allowsWrites;
  final bool subscriptionExempt;
  final TenantLifecycle lifecycle;

  bool hasFeature(String code) => features.contains(code);

  @override
  List<Object?> get props => [
        id,
        name,
        companyNameEn,
        slug,
        logoUrl,
        primaryColor,
        secondaryColor,
        features,
        allowsWrites,
        subscriptionExempt,
        lifecycle,
      ];
}
