import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';

/// FR-014 Emergency ICE Card screen with offline caching and per-section toggles.
class EmergencyIceCardScreen extends ConsumerStatefulWidget {
  const EmergencyIceCardScreen({super.key});

  @override
  ConsumerState<EmergencyIceCardScreen> createState() =>
      _EmergencyIceCardScreenState();
}

class _EmergencyIceCardScreenState
    extends ConsumerState<EmergencyIceCardScreen> {
  static const _cacheKey = 'ice_card_cache_v1';

  bool _loading = true;
  bool _fromOfflineCache = false;
  bool _savingConfig = false;
  String? _error;
  Map<String, dynamic>? _card;

  @override
  void initState() {
    super.initState();
    unawaited(Future.microtask(_loadIceCard));
  }

  Future<void> _loadIceCard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final storage = ref.read(secureStorageProvider);
    try {
      final dio = ref.read(dioProvider);
      final res = await dio.get<dynamic>('/phr/me/ice-card');
      final raw = res.data;
      final data = raw is Map<String, dynamic> && raw['data'] is Map
          ? Map<String, dynamic>.from(raw['data'] as Map)
          : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
      await storage.write(key: _cacheKey, value: jsonEncode(data));
      if (!mounted) return;
      setState(() {
        _card = data;
        _fromOfflineCache = false;
        _loading = false;
      });
    } on Object {
      final cached = await storage.read(key: _cacheKey);
      if (cached != null && cached.isNotEmpty) {
        final decoded = jsonDecode(cached) as Map<String, dynamic>;
        if (!mounted) return;
        setState(() {
          _card = decoded;
          _fromOfflineCache = true;
          _loading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _error = 'Could not load Emergency ICE Card.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _toggleSection(String key, bool value) async {
    if (_savingConfig) return;
    setState(() => _savingConfig = true);
    try {
      final dio = ref.read(dioProvider);
      final res = await dio.patch<dynamic>(
        '/phr/me/ice-card',
        data: {key: value},
      );
      final raw = res.data;
      final data = raw is Map<String, dynamic> && raw['data'] is Map
          ? Map<String, dynamic>.from(raw['data'] as Map)
          : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
      await ref
          .read(secureStorageProvider)
          .write(key: _cacheKey, value: jsonEncode(data));
      if (!mounted) return;
      setState(() {
        _card = data;
        _fromOfflineCache = false;
      });
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update ICE visibility settings.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _savingConfig = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final card = _card;
    final patient = (card?['patient'] as Map?)?.cast<String, dynamic>() ?? {};
    final config =
        (card?['sectionConfig'] as Map?)?.cast<String, dynamic>() ?? {};
    final allergies = (card?['allergies'] as List?) ?? const [];
    final conditions = (card?['conditions'] as List?) ?? const [];
    final medications = (card?['medications'] as List?) ?? const [];
    final contacts = (card?['contacts'] as List?) ?? const [];

    bool isVisible(String k) => config[k] != false;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUr ? 'ہنگامی ICE کارڈ' : 'Emergency ICE Card'),
        actions: [
          IconButton(
            tooltip: isUr ? 'تازہ کریں' : 'Refresh',
            onPressed: _loadIceCard,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && card == null
              ? AppErrorState(errorMessage: _error!, onRetry: _loadIceCard)
              : ListView(
                  padding: const EdgeInsets.all(DesignTokens.space16),
                  children: [
                    if (_fromOfflineCache)
                      Card(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(DesignTokens.space12),
                          child: Text(
                            isUr
                                ? 'آف لائن محفوظ شدہ کاپی دکھائی جا رہی ہے'
                                : 'Offline cached copy (last synced data)',
                          ),
                        ),
                      ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.emergency_outlined),
                        title: Text(
                          (patient['fullName'] as String?) ?? 'Patient',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        subtitle: isVisible('bloodGroup')
                            ? Text(
                                '${isUr ? 'بلڈ گروپ' : 'Blood Group'}: ${(patient['bloodType'] as String?) ?? (isUr ? 'درج نہیں' : 'Not set')}',
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space12),
                    _buildSectionToggle(
                      context,
                      title: isUr ? 'بلڈ گروپ' : 'Blood Group',
                      value: isVisible('bloodGroup'),
                      onChanged: (v) => _toggleSection('bloodGroup', v),
                    ),
                    _buildSectionToggle(
                      context,
                      title: isUr ? 'الرجی' : 'Allergies',
                      value: isVisible('allergies'),
                      onChanged: (v) => _toggleSection('allergies', v),
                      items: allergies
                          .map(
                            (a) => (a as Map)['codeDisplay']?.toString() ?? '',
                          )
                          .where((s) => s.isNotEmpty)
                          .toList(),
                      emptyText:
                          isUr ? 'کوئی الرجی درج نہیں' : 'No active allergies',
                    ),
                    _buildSectionToggle(
                      context,
                      title: isUr ? 'فعال بیماریاں' : 'Active Conditions',
                      value: isVisible('conditions'),
                      onChanged: (v) => _toggleSection('conditions', v),
                      items: conditions
                          .map(
                            (c) => (c as Map)['codeDisplay']?.toString() ?? '',
                          )
                          .where((s) => s.isNotEmpty)
                          .toList(),
                      emptyText: isUr
                          ? 'کوئی فعال بیماری نہیں'
                          : 'No active conditions',
                    ),
                    _buildSectionToggle(
                      context,
                      title: isUr ? 'موجودہ ادویات' : 'Current Medications',
                      value: isVisible('medications'),
                      onChanged: (v) => _toggleSection('medications', v),
                      items: medications
                          .map((m) {
                            final map = m as Map;
                            final n = map['name']?.toString() ?? '';
                            final d = map['dosage']?.toString();
                            return d != null && d.isNotEmpty ? '$n ($d)' : n;
                          })
                          .where((s) => s.isNotEmpty)
                          .toList(),
                      emptyText: isUr
                          ? 'کوئی دوائی درج نہیں'
                          : 'No current medications',
                    ),
                    _buildSectionToggle(
                      context,
                      title: isUr ? 'ہنگامی رابطے' : 'Emergency Contacts',
                      value: isVisible('contacts'),
                      onChanged: (v) => _toggleSection('contacts', v),
                      items: contacts
                          .map((c) {
                            final map = c as Map;
                            return '${map['name'] ?? ''} (${map['relationship'] ?? ''}) · ${map['phone'] ?? ''}';
                          })
                          .where((s) => s.trim().isNotEmpty)
                          .toList(),
                      emptyText: isUr
                          ? 'کوئی ہنگامی رابطہ نہیں'
                          : 'No emergency contacts',
                    ),
                  ],
                ),
    );
  }

  Widget _buildSectionToggle(
    BuildContext context, {
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    List<String>? items,
    String? emptyText,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: DesignTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            value: value,
            onChanged: _savingConfig ? null : onChanged,
          ),
          if (value && items != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.space16,
                0,
                DesignTokens.space16,
                DesignTokens.space12,
              ),
              child: items.isEmpty
                  ? Text(
                      emptyText ?? '',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: items
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('• $item'),
                            ),
                          )
                          .toList(),
                    ),
            ),
        ],
      ),
    );
  }
}
