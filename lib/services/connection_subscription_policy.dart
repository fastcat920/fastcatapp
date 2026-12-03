/// A short-lived fast path for a complete subscription fetched in this session.
bool canReuseVerifiedSubscription({
  required Duration? verificationAge,
  required DateTime now,
  required int transferLimit,
  required int usedBytes,
  required DateTime? expiresAt,
  required DateTime? nextResetAt,
}) {
  if (verificationAge == null ||
      verificationAge >= const Duration(minutes: 1) ||
      transferLimit <= 0 ||
      usedBytes < 0 ||
      usedBytes >= transferLimit - transferLimit ~/ 10) {
    return false;
  }
  if (expiresAt != null &&
      !expiresAt.isAfter(now.add(const Duration(hours: 1)))) {
    return false;
  }
  return nextResetAt == null ||
      nextResetAt.isAfter(now.add(const Duration(minutes: 1)));
}
