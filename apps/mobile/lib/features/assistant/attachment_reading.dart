// Reads a report, prescription or result picture into a draft, for "Read a report" and for a
// picture or file she adds in Ask femio (ADR-089, ADR-090).
//
// Why it exists: both places need the same decision, and one copy keeps them honest. With
// Gemini Nano the pages are read on the phone (ONLY_ON_DEVICE). Without it, and only when the
// phone can reach Cloud boost, femio asks first: her "Read my reports in the cloud" consent and
// a preview of exactly what goes, then Send. Nothing here writes to her record; the screens
// show the draft for her to check.

import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../app.dart';
import '../../data/assistant_gateway.dart';
import '../../domain/assistant/approved_record.dart';
import '../../domain/assistant/record_draft.dart';
import 'assistant_scope.dart';
import 'cloud_reading.dart';

/// What came of reading the pages: the [draft] (null when nothing usable came back), whether
/// Google's cloud AI read it ([cloud]), whether she declined the cloud preview ([declined]),
/// whether femio tried the cloud and got nothing ([triedCloud]), and whether this phone has no
/// AI that can read pictures at all ([noAi]).
class ReportReading {
  const ReportReading({this.draft, this.cloud = false, this.declined = false, this.triedCloud = false, this.noAi = false});
  final RecordDraft? draft;
  final bool cloud;
  final bool declined;
  final bool triedCloud;
  final bool noAi;

  /// True when the draft holds at least one line she can check and save.
  bool get hasLines => (draft?.lines ?? const []).isNotEmpty;
}

/// The pictures the AI reads for document [documentId]: the photo itself, or the first
/// [maxScanPages] PDF pages. Empty when the document is gone or cannot be drawn.
Future<List<Uint8List>> documentPages(FemioController controller, String documentId) async {
  final docs = controller.documents;
  final a = docs.byId(documentId);
  final bytes = await docs.bytes(documentId);
  if (a == null || bytes == null) return const [];
  if (a.isImage) return [bytes];
  final pages = await controller.deviceFiles.pdfPages(bytes);
  return pages.take(maxScanPages).toList();
}

/// The pictures of several documents in the order she added them, at most [maxScanPages] in
/// all, so a message with three photos is read as one report.
Future<List<Uint8List>> documentsPages(FemioController controller, List<String> documentIds) async {
  final all = <Uint8List>[];
  for (final id in documentIds) {
    if (all.length >= maxScanPages) break;
    all.addAll(await documentPages(controller, id));
  }
  return all.take(maxScanPages).toList();
}

/// Reads [pages] into a draft dated against [today] (ISO): on the phone with Gemini Nano, or in
/// the cloud only after she approves it (ADR-089). Never throws; a failure is an empty reading.
Future<ReportReading> readReportPages(
  BuildContext context,
  FemioController controller, {
  required List<Uint8List> pages,
  required String today,
}) async {
  if (pages.isEmpty) return const ReportReading();
  final gateway = AssistantScope.gatewayOf(context);
  final status = await gateway.status();
  if (status.canRunPrivate) {
    final result = await gateway.readDocument(pages, today);
    return ReportReading(draft: result.value, cloud: result.ranOn == RanOn.cloud);
  }
  if (!status.canRunHybrid || !context.mounted) return const ReportReading(noAi: true);
  // No Gemini Nano here: ask before anything goes to the cloud (ADR-089).
  final approved = await approveCloudReading(
    context,
    controller,
    reading: RecordReading.report,
    pages: pages,
    today: today,
  );
  if (approved == null) return const ReportReading(declined: true);
  final consent = controller.profile?.settings.cloud;
  if (consent == null) return const ReportReading(triedCloud: true);
  final result = await gateway.readDocumentInCloud(approved, consent);
  return ReportReading(draft: result.value, cloud: result.ranOn == RanOn.cloud, triedCloud: true);
}
