import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';

/// Local-only AI Assistant preview screen.
/// Makes zero network or AI service calls and stores no patient data.
class AiAssistantPreviewScreen extends StatefulWidget {
  const AiAssistantPreviewScreen({super.key});

  @override
  State<AiAssistantPreviewScreen> createState() =>
      _AiAssistantPreviewScreenState();
}

class _AiAssistantPreviewScreenState extends State<AiAssistantPreviewScreen> {
  final TextEditingController _inputController = TextEditingController();
  final List<({bool isUser, String text})> _messages = [];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _title(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return isUrdu ? 'اے آئی اسسٹنٹ (پیش نظارہ)' : 'AI Assistant (Preview)';
  }

  String _bannerText(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return isUrdu
        ? 'پیش نظارہ – ابھی فعال نہیں ہے۔ یہ اسسٹنٹ طبی مشورہ نہیں دیتا۔ اگر آپ خطرے میں ہیں یا خود کو نقصان پہنچانے کا سوچ رہے ہیں تو فوراً ایمرجنسی سروسز یا کسی قابلِ اعتماد شخص سے رابطہ کریں۔'
        : 'Preview – not active yet. This assistant does not give medical advice. If you are in danger or thinking about harming yourself, contact emergency services or someone you trust now.';
  }

  String _fixedReply(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return isUrdu
        ? 'اے آئی اسسٹنٹ جلد آ رہا ہے۔ یہ آپ کو اپنے موڈ کو سمجھنے اور درست مدد تلاش کرنے میں مدد دے گا۔'
        : 'The AI assistant is coming soon. It will help you understand your mood and find the right support.';
  }

  String _inputHint(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return isUrdu ? 'یہاں پیغام لکھیں...' : 'Type a message...';
  }

  String _sendLabel(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    return isUrdu ? 'بھیجیں' : 'Send';
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    final reply = _fixedReply(context);
    setState(() {
      _messages
        ..add((isUser: true, text: text))
        ..add((isUser: false, text: reply));
      _inputController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final vitality = context.vitality;

    return Scaffold(
      appBar: AppBar(title: Text(_title(context))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                children: [
                  Semantics(
                    liveRegion: true,
                    label: _bannerText(context),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(DesignTokens.space16),
                      padding: const EdgeInsets.all(DesignTokens.space12),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(
                          DesignTokens.radiusMedium,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: colorScheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: DesignTokens.space8),
                          Expanded(
                            child: Text(
                              _bannerText(context),
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_messages.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.space16,
                      ),
                      child: AppCard(
                        child: Text(
                          _fixedReply(context),
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignTokens.space16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < _messages.length; i++) ...[
                            if (i > 0) const SizedBox(height: DesignTokens.space8),
                            Align(
                              alignment: _messages[i].isUser
                                  ? AlignmentDirectional.centerEnd
                                  : AlignmentDirectional.centerStart,
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 320),
                                padding: const EdgeInsets.all(
                                  DesignTokens.space12,
                                ),
                                decoration: BoxDecoration(
                                  color: _messages[i].isUser
                                      ? vitality.brandPrimary
                                      : colorScheme.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(
                                    DesignTokens.radiusMedium,
                                  ),
                                ),
                                child: Text(
                                  _messages[i].text,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: _messages[i].isUser
                                        ? colorScheme.onPrimary
                                        : colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(DesignTokens.space16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: _inputHint(context),
                        labelText: _inputHint(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: DesignTokens.space8),
                  Semantics(
                    button: true,
                    label: _sendLabel(context),
                    child: FilledButton(
                      onPressed: _sendMessage,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Icon(Icons.send_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
