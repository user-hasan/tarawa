import 'package:flutter/material.dart';

import '../../../core/widgets/app_widgets.dart';
import '../../../shared/state/app_store.dart';
import '../models/farmer.dart';

/// Deletes [farmer] after confirmation, applying the TAR-07 rule:
/// a farmer that still owns farms is never deleted, because that would leave
/// `Farm.ownerId` pointing at a missing record.
///
/// Returns `true` only when the farmer was actually deleted.
Future<bool> confirmAndDeleteFarmer(
  BuildContext context,
  AppStore store,
  Farmer farmer,
) async {
  final int linkedFarms = store.farmList
      .where((farm) => farm.ownerId == farmer.id)
      .length;

  if (linkedFarms > 0) {
    await showAppDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AppDialog(
          title: 'لا يمكن حذف المزارع',
          icon: Icons.link_outlined,
          content: Text(
            'هذا المزارع مرتبط بـ $linkedFarms مزرعة. '
            'أعد تعيين ملكية المزارع أو احذفها أولًا ثم أعد المحاولة.',
            style: Theme.of(dialogContext).textTheme.bodyMedium,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('حسنًا'),
            ),
          ],
        );
      },
    );
    return false;
  }

  final bool confirmed = await showAppConfirmationDialog(
    context,
    title: 'حذف المزارع',
    message: 'هل تريد حذف «${farmer.name}»؟ لا يمكن التراجع عن هذا الإجراء.',
    confirmLabel: 'حذف',
    destructive: true,
  );

  if (!confirmed || !context.mounted) {
    return false;
  }

  await store.deleteFarmer(farmer.id);
  return true;
}
