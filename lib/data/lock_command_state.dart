/// Acceptance by the server is distinct from fresh, matching telemetry.
enum LockCommandPhase { sending, awaitingTelemetry, confirmed, unconfirmed }

class LockCommandState {
  final bool block;
  final DateTime requestedAt;
  final LockCommandPhase phase;
  const LockCommandState({required this.block, required this.requestedAt, required this.phase});
  bool get pending => phase == LockCommandPhase.sending || phase == LockCommandPhase.awaitingTelemetry;
  LockCommandState accepted(bool accepted) => LockCommandState(
    block: block,
    requestedAt: requestedAt,
    phase: phase == LockCommandPhase.confirmed || phase == LockCommandPhase.unconfirmed
        ? phase
        : accepted
        ? LockCommandPhase.awaitingTelemetry
        : LockCommandPhase.unconfirmed,
  );
  LockCommandState observe({required bool? blocked, required DateTime? sampledAt}) {
    if (blocked != block || sampledAt == null || !sampledAt.isAfter(requestedAt)) return this;
    return LockCommandState(block: block, requestedAt: requestedAt, phase: LockCommandPhase.confirmed);
  }
}
