import Observation

/// Privacy build: no input counters, history, persistence, or event callbacks.
@Observable @MainActor
final class StatsManager {}
