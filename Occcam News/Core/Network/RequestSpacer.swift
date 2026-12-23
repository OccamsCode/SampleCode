//
//  RequestSpacer.swift
//  Occcam News
//

/// Decides when each request may start.
protocol RequestSpacing: Sendable {
    /// Returns when the next request may start, or throws if the task is cancelled while waiting.
    func waitForTurn() async throws
}

/// Spaces out requests to fit GNews's limit of one per second on the Free plan.
actor RequestSpacer: RequestSpacing {
    private let interval: Duration
    private var nextTurn = ContinuousClock.now

    /// The default is slightly over a second, in case the network delivers two requests closer together.
    init(interval: Duration = .milliseconds(1100)) {
        self.interval = interval
    }

    /// Returns when the next request may start.
    /// If the task is cancelled while waiting, it throws and leaves the turn for the next request.
    func waitForTurn() async throws {
        // Another request may take the turn during the wait, so check again after it
        while nextTurn > .now {
            try await Task.sleep(until: nextTurn, clock: .continuous)
        }
        try Task.checkCancellation()
        nextTurn = .now + interval
    }
}
