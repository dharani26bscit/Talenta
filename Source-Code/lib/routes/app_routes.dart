import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../screens/skill_details_screen.dart';
import '../widgets/new_request_sheet.dart';

/// Centralized navigation helpers for Talenta.
abstract final class AppRoutes {
  static Future<void> openNewRequestSheet(
    BuildContext context,
    TalentaProvider provider,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => NewRequestSheet(provider: provider),
    );
  }

  static Future<void> openRequestDetail(
    BuildContext context,
    TalentaProvider provider,
    SkillRequest request,
  ) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => SkillDetailsScreen(
          provider: provider,
          requestId: request.id,
        ),
      ),
    );
  }
}
