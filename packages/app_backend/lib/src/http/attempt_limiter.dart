/// Counts failed attempts per identity and refuses once there are too many.
///
/// Guessing a password over HTTP is only expensive if something makes it
/// expensive. The key derivation costs the server as much as the attacker, so
/// it caps the rate and nothing else: a password worth guessing is still worth
/// guessing a few hundred thousand times.
///
/// Held in memory on purpose. Persisting it would let anyone who can reach the
/// endpoint grow the encrypted store, and a restart clearing the counters costs
/// an attacker a restart they cannot ask for.
class AttemptLimiter {
  AttemptLimiter({
    required this.maxAttempts,
    required this.lockout,
    required this.window,
  });

  /// Failures allowed inside [window] before [check] starts refusing.
  final int maxAttempts;

  /// How long a refusal lasts once the allowance is spent.
  final Duration lockout;

  /// Failures older than this stop counting, so an occasional typo never
  /// accumulates into a lockout.
  final Duration window;

  /// Identities remembered before the stale ones are swept out. The caller
  /// picks the name being tried, so without a sweep anyone who can reach the
  /// sign-in page decides how much memory this takes.
  static const int _sweepAbove = 256;

  /// Longest identity told apart from the next, for the same reason.
  static const int _identityLength = 128;

  static String _key(String identity) => identity.length <= _identityLength
      ? identity
      : identity.substring(0, _identityLength);

  int get trackedIdentities => _failures.length;

  final Map<String, List<DateTime>> _failures = {};
  final Map<String, DateTime> _lockedUntil = {};

  /// How long [rawIdentity] must wait, or null when it may try now.
  Duration? retryAfter(String rawIdentity, {required DateTime now}) {
    final identity = _key(rawIdentity);
    final until = _lockedUntil[identity];
    if (until == null) return null;
    if (!until.isAfter(now)) {
      _lockedUntil.remove(identity);
      _failures.remove(identity);
      return null;
    }
    return until.difference(now);
  }

  /// Records a failure, locking [rawIdentity] out once the allowance is spent.
  void recordFailure(String rawIdentity, {required DateTime now}) {
    final identity = _key(rawIdentity);
    if (_failures.length >= _sweepAbove) _sweep(now);
    final recent =
        (_failures[identity] ?? <DateTime>[])
            .where((at) => now.difference(at) < window)
            .toList()
          ..add(now);
    _failures[identity] = recent;
    if (recent.length >= maxAttempts) {
      _lockedUntil[identity] = now.add(lockout);
    }
  }

  void _sweep(DateTime now) {
    _lockedUntil.removeWhere((_, until) => !until.isAfter(now));
    _failures.removeWhere(
      (identity, at) =>
          !_lockedUntil.containsKey(identity) &&
          now.difference(at.last) >= window,
    );
  }

  /// Forgets [rawIdentity]'s failures, which is what a success means.
  void recordSuccess(String rawIdentity) {
    final identity = _key(rawIdentity);
    _failures.remove(identity);
    _lockedUntil.remove(identity);
  }
}
