import 'package:flutter/widgets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';

String localizedError(BuildContext context, Object error) {
  final l10n = context.l10n;
  return switch (ErrorMapper.fromObject(error).errorCode) {
    'BAD_REQUEST' => l10n.errorBadRequest,
    'UNAUTHORIZED' => l10n.errorUnauthorized,
    'FORBIDDEN' => l10n.errorForbidden,
    'NOT_FOUND' => l10n.errorNotFound,
    'METHOD_NOT_ALLOWED' => l10n.errorMethodNotAllowed,
    'CONFLICT' => l10n.errorConflict,
    'UNPROCESSABLE_ENTITY' => l10n.errorUnprocessableEntity,
    'TOO_MANY_REQUESTS' => l10n.errorTooManyRequests,
    'INTERNAL_SERVER_ERROR' => l10n.errorInternalServerError,
    'NOT_IMPLEMENTED' => l10n.errorNotImplemented,
    'BAD_GATEWAY' => l10n.errorBadGateway,
    'SERVICE_UNAVAILABLE' => l10n.errorServiceUnavailable,
    'DATABASE_ERROR' => l10n.errorDatabaseError,
    'PAYLOAD_TOO_LARGE' => l10n.errorPayloadTooLarge,
    'PRACTITIONER_NOT_APPROVED' => l10n.errorPractitionerNotApproved,
    'REJECTION_REASON_REQUIRED' => l10n.errorRejectionReasonRequired,
    'USER_NOT_VERIFIED' => l10n.errorUserNotVerified,
    'INVALID_STATUS_TRANSITION' => l10n.errorInvalidStatusTransition,
    'DECISION_ALREADY_RECORDED' => l10n.errorDecisionAlreadyRecorded,
    'REGISTRATION_CONFLICT' => l10n.errorRegistrationConflict,
    'DUPLICATE_REGISTRATION_NUMBER' => l10n.errorDuplicateRegistrationNumber,
    'ACCOUNT_EXISTS' => l10n.errorAccountExists,
    'PENDING_VERIFICATION' => l10n.errorPendingVerification,
    'PRACTITIONER_REJECTED' => l10n.errorPractitionerRejected,
    'ORGANIZATION_PENDING' => l10n.errorOrganizationPending,
    'ACCOUNT_SUSPENDED' => l10n.errorAccountSuspended,
    'ACCOUNT_LOCKED' => l10n.errorAccountLocked,
    'MFA_REQUIRED' => l10n.errorMfaRequired,
    'MFA_INVALID' => l10n.errorMfaInvalid,
    'INVALID_CREDENTIALS' => l10n.errorInvalidCredentials,
    'OTP_INVALID' => l10n.errorOtpInvalid,
    'OTP_EXPIRED' => l10n.errorOtpExpired,
    'RATE_LIMITED' => l10n.errorRateLimited,
    'WRONG_PORTAL' => l10n.errorWrongPortal,
    'SLOT_OVERLAP' => l10n.errorSlotOverlap,
    'SLOT_ALREADY_BOOKED' => l10n.errorSlotAlreadyBooked,
    'APPOINTMENT_NOT_CANCELLABLE' => l10n.errorAppointmentNotCancellable,
    'APPOINTMENT_NOT_COMPLETABLE' => l10n.errorAppointmentNotCompletable,
    _ => l10n.errorFallback,
  };
}
