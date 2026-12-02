import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/widgets/app_page.dart';
import 'account_panel.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: context.l10n.moreTitle,
      slivers: const [SliverToBoxAdapter(child: AccountPanel())],
    );
  }
}
