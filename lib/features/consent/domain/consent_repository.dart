import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';

/// Abstract domain contract for Consent Management and Access Audit Log repository.
abstract class ConsentRepository {
  Future<ConsentModel> grantConsent({
    required String granteeType,
    required String granteeId,
    required String dataType,
    required String purpose,
    required String periodEnd,
    String? periodStart,
    String? notes,
  });

  Future<ConsentPaginatedList<ConsentModel>> getMyConsents({
    String? status,
    String? granteeType,
    String? dataType,
    String? purpose,
    int page = 1,
    int limit = 20,
  });

  Future<ConsentModel> withdrawConsent(
    String id, {
    String? withdrawnReason,
  });

  Future<ConsentPaginatedList<ConsentModel>> getReceivedConsents({
    String? status,
    int page = 1,
    int limit = 20,
  });

  Future<ConsentPaginatedList<AccessLogModel>> getAccessLog({
    String? actionCode,
    String? outcome,
    int page = 1,
    int limit = 20,
  });
}
