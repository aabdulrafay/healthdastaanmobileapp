import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Screen displayed when a practitioner logs in before administrator approval
/// (`PRACTITIONER_NOT_APPROVED`) or after rejection.
class AwaitingApprovalScreen extends StatelessWidget {
  const AwaitingApprovalScreen({
    super.key,
    this.message,
    this.isRejected = false,
  });

  final String? message;
  final bool isRejected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isRejected ? 'Application Status' : 'Awaiting Approval'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isRejected
                              ? colorScheme.errorContainer
                              : const Color(0xFFFFF4E5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isRejected
                              ? Icons.cancel_outlined
                              : Icons.hourglass_top_rounded,
                          size: 48,
                          color: isRejected
                              ? colorScheme.error
                              : const Color(0xFFB26A00),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        isRejected
                            ? 'Practitioner Application Rejected'
                            : 'Practitioner Account Awaiting Approval',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message?.isNotEmpty == true
                            ? message!
                            : isRejected
                                ? 'Your practitioner verification request was not approved. Please review the reason and contact support.'
                                : 'Your account has been verified, and your medical credentials are currently under administrator review. Practitioner access will unlock once approved.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () => context.go('/auth/login'),
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('Back to Sign In'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
