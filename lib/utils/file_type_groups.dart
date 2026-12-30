import 'package:file_selector/file_selector.dart';

import '../l10n/app_localizations.dart';

// Every group names its types three ways because no two pickers read the same
// one. iOS takes only uniform type identifiers and throws on a group without
// them, Android filters on MIME types, and desktop goes by extension.

const kJsonFiles = XTypeGroup(
  label: 'JSON',
  extensions: ['json'],
  mimeTypes: ['application/json'],
  uniformTypeIdentifiers: ['public.json'],
);

const kCsvFiles = XTypeGroup(
  label: 'CSV',
  extensions: ['csv'],
  mimeTypes: _csvMimeTypes,
  uniformTypeIdentifiers: [_csvIdentifier],
);

XTypeGroup bankExportFiles(AppLocalizations l10n) => XTypeGroup(
  label: l10n.fileTypeBankExport,
  extensions: ['csv', 'xlsx'],
  mimeTypes: [
    ..._csvMimeTypes,
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ],
  uniformTypeIdentifiers: [
    _csvIdentifier,
    'org.openxmlformats.spreadsheetml.sheet',
  ],
);

XTypeGroup imageFiles(AppLocalizations l10n) => XTypeGroup(
  label: l10n.fileTypeImages,
  extensions: ['jpg', 'jpeg', 'png', 'webp'],
  mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
  uniformTypeIdentifiers: ['public.jpeg', 'public.png', 'org.webmproject.webp'],
);

const kZipFiles = XTypeGroup(
  label: 'ZIP',
  extensions: ['zip'],
  mimeTypes: ['application/zip'],
  uniformTypeIdentifiers: ['public.zip-archive'],
);

/// Both, because Android files a CSV under one or the other depending on which
/// app saved it.
const _csvMimeTypes = ['text/csv', 'text/comma-separated-values'];

const _csvIdentifier = 'public.comma-separated-values-text';
