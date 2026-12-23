import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Redesigned Doctor Mode Requests tab (Instant & Time Requests shell for G2/G4/G6).
class DoctorRequestsTab extends StatelessWidget {
  const DoctorRequestsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: () => HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
          ),
          title: Text(isUr ? 'درخواستیں' : 'Requests'),
          bottom: TabBar(
            tabs: [
              Tab(text: isUr ? 'فوری مشاورت' : 'Instant'),
              Tab(text: isUr ? 'وقت کی درخواستیں' : 'Time Requests'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Padding(
              padding: const EdgeInsets.all(DesignTokens.space16),
              child: AppEmptyState(
                icon: Icons.bolt_rounded,
                title: isUr ? 'کوئی فوری درخواست نہیں' : 'No instant requests',
                description: isUr
                    ? 'جب مریض فوری مشاورت کی درخواست کریں گے تو وہ یہاں نظر آئیں گی۔'
                    : 'Incoming instant consultation requests will appear here.',
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(DesignTokens.space16),
              child: AppEmptyState(
                icon: Icons.schedule_send_rounded,
                title: isUr ? 'کوئی وقت کی درخواست نہیں' : 'No time requests',
                description: isUr
                    ? 'مریضوں کی جانب سے تجویز کردہ اوقات کی درخواستیں یہاں نظر آئیں گی۔'
                    : 'Patient appointment time requests will appear here for confirmation.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
