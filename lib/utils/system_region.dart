// coverage:ignore-file
// Platform channel and conditional import shim.
import 'system_region_stub.dart'
    if (dart.library.io) 'system_region_io.dart'
    as region;

/// The operating system's region as an ISO country code, or null when the
/// platform does not say.
Future<String?> resolveSystemRegion() => region.resolveSystemRegion();
