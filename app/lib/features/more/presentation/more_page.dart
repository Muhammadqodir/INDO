import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/widgets/app_page.dart';
import '../../../core/ui/widgets/page_header.dart';
import 'account_panel.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      slivers: [
        SliverToBoxAdapter(child: PageHeader(title: context.l10n.moreTitle)),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
        const SliverToBoxAdapter(child: AccountPanel()),
      ],
    );
  }
}
