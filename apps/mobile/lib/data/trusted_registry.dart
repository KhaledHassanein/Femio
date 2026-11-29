// Loads the bundled trusted-source registry once (ADR-079).
//
// Why it exists: the registry is a file inside the app, read from the asset bundle, never from
// the network. Parsing it is the one moment its licence rule is checked
// (`SourceRegistry.fromJson`); a broken file gives an empty registry, so "Ask femio" says
// "not covered" instead of crashing, and the registry test fails before any release.
//
// Parsing runs on a background isolate (build 10 fix). Flutter now runs Dart on Android's main
// thread, and tagging every entry with its topics took about 12 s of CPU on a Galaxy A16: the
// app froze after onboarding and Android reported "not responding" (ANR, 2026-11-29, stack
// symbolised to SourceRegistry.fromJson → topicsOf).

import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:isolate';

import 'package:flutter/services.dart';

import '../domain/assistant/source_registry.dart';

/// Where the registry lives in the app bundle (declared in pubspec.yaml).
const registryAsset = 'assets/trusted_sources/registry.json';

SourceRegistry? _cached;

/// A load in progress, shared so the start-up warm-up and Ask femio parse the file once.
Future<SourceRegistry>? _pending;

/// Widget tests drive fake time, which a background isolate would escape; the app parses
/// off the UI thread.
final bool _offMain = !Platform.environment.containsKey('FLUTTER_TEST');

/// The registry, read from [bundle] (defaults to the app's own) on first use and kept after.
/// Returns [SourceRegistry.empty] when the file cannot be read or parsed (and tries again on
/// the next call).
Future<SourceRegistry> loadTrustedRegistry([AssetBundle? bundle]) async {
  final cached = _cached;
  if (cached != null) return cached;
  final pending = _pending ??= _load(bundle ?? rootBundle);
  try {
    final registry = await pending;
    if (!identical(registry, SourceRegistry.empty)) _cached = registry;
    return registry;
  } finally {
    if (identical(_pending, pending)) _pending = null;
  }
}

Future<SourceRegistry> _load(AssetBundle bundle) async {
  try {
    final raw = await bundle.loadString(registryAsset);
    return _offMain ? await Isolate.run(() => parseRegistry(raw)) : parseRegistry(raw);
  } on Object {
    return SourceRegistry.empty;
  }
}

/// Parses the registry file [raw]. Top-level so a background isolate can run it; throws
/// [FormatException] on a bad file.
SourceRegistry parseRegistry(String raw) => SourceRegistry.fromJson(jsonDecode(raw) as Map<String, Object?>);
