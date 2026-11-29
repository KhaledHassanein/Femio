// One way to add files anywhere she talks to femio: Ask femio, "Tell femio" (Say it) and the
// report scan. Owner 2026-11-29: the attach button sits beside the mic everywhere and offers
// the camera, the photo library or files, with several at once.
//
// Why it exists: each screen had its own picker sheet with different choices, and one of them
// crashed when the system picker returned several files. This file owns the sheet, the picking
// and saving each file to My documents, so every screen behaves the same.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app.dart';
import '../../data/document_source.dart';
import '../../data/record_documents.dart' show AddDocumentFailure;
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/spacing.dart';

/// Where a file comes from.
enum AttachSource { camera, gallery, file }

/// A file she added and femio kept in My documents, waiting to be sent or read.
class ChatAttachment {
  const ChatAttachment({required this.documentId, required this.name, this.thumbnail});
  final String documentId;
  final String name;

  /// The picture itself, for a small preview; null for a PDF.
  final Uint8List? thumbnail;
}

/// Asks where to add files from: the camera, the photo library or files. [note] is the line
/// under the choices (what femio does with them); null when she closes the sheet.
Future<AttachSource?> pickAttachSource(BuildContext context, {String? note}) {
  final l = L10n.of(context);
  return showModalBottomSheet<AttachSource>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(space5, 0, space5, space2),
          child: Text(l.chatAttachTitle, style: Theme.of(ctx).textTheme.titleMedium),
        ),
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(l.recDocsTakePhoto),
          onTap: () => Navigator.of(ctx).pop(AttachSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(l.chatAttachGallery),
          subtitle: Text(l.attachUpTo(maxPickedFiles)),
          onTap: () => Navigator.of(ctx).pop(AttachSource.gallery),
        ),
        ListTile(
          leading: const Icon(Icons.upload_file_outlined),
          title: Text(l.recDocsAddFile),
          subtitle: Text(l.attachUpTo(maxPickedFiles)),
          onTap: () => Navigator.of(ctx).pop(AttachSource.file),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(space5, space2, space5, space4),
          child: Text(note ?? l.chatAttachWhy, style: Theme.of(ctx).textTheme.bodySmall),
        ),
      ]),
    ),
  );
}

/// Shows the attach sheet, picks up to [room] files and keeps each in My documents. Returns
/// what was kept, in the order picked (empty when she cancels). A file that is too large or
/// of a type femio cannot read is skipped with a short message; the others are kept.
Future<List<ChatAttachment>> addAttachments(
  BuildContext context,
  FemioController controller, {
  int room = maxPickedFiles,
  String? note,
}) async {
  if (room <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L10n.of(context).attachFull(maxPickedFiles))));
    return const [];
  }
  final l = L10n.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final source = await pickAttachSource(context, note: note);
  if (source == null) return const [];
  final files = controller.deviceFiles;
  final picked = switch (source) {
    AttachSource.camera => [?await files.takePhoto()],
    AttachSource.gallery => await files.pickFromGalleryMany(),
    AttachSource.file => await files.pickFiles(),
  };
  final kept = <ChatAttachment>[];
  String? problem;
  for (final p in picked.take(room)) {
    if (p.tooLarge) {
      problem = l.recDocsTooLarge;
      continue;
    }
    final name = p.name.isNotEmpty ? p.name : l.recDocsPhotoName(DateFormat.yMMMd(l.localeName).add_Hm().format(DateTime.now()));
    final result = await controller.documents.add(p.bytes, name, mime: p.mime);
    final added = result.attachment;
    if (added == null) {
      problem = switch (result.failure!) {
        AddDocumentFailure.tooLarge => l.recDocsTooLarge,
        AddDocumentFailure.unsupportedType => l.recDocsUnsupported,
        AddDocumentFailure.empty => l.recDocUnreadable,
      };
      continue;
    }
    final thumb = added.isImage ? await controller.documents.bytes(added.id) : null;
    kept.add(ChatAttachment(documentId: added.id, name: name, thumbnail: thumb));
  }
  if (picked.length > room) problem = l.attachFull(maxPickedFiles);
  if (problem != null) messenger.showSnackBar(SnackBar(content: Text(problem)));
  return kept;
}

/// The "+" that adds a photo or a file, the same in every box where she writes to femio.
class AttachButton extends StatelessWidget {
  const AttachButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: L10n.of(context).attachReport,
        onPressed: onPressed,
        icon: Icon(Icons.add_circle_outline_rounded, color: context.palette.primary),
      );
}
