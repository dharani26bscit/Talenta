import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../widgets/new_request_sheet.dart';
import '../widgets/request_detail_sheet.dart';

/// Centralized modal/sheet navigation helpers for Talenta.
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
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => RequestDetailSheet(
        provider: provider,
        requestId: request.id,
      ),
    );
  }
}
