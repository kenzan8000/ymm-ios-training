import os

/// Runs `operation` and stops waiting for it as soon as the calling task is cancelled.
///
/// Some async functions ignore cancellation, typically a callback API wrapped in a continuation that has no
/// cancellation handler. Awaiting one directly keeps a cancelled task, and everything it retains, alive until
/// the operation finishes. This function adds the missing handling from outside, which is why it is more
/// involved than a plain `await`. `operation` itself is not stopped. Its result is dropped.
///
/// For example, `YumemiWeather.asyncFetchWeather` ignores cancellation and takes two seconds to return.
nonisolated func withCancellation<T: Sendable>(
    _ operation: @escaping @Sendable () async throws -> T
) async throws -> T {
    let resumer = OnceResumer<T>()
    return try await withTaskCancellationHandler {
        try await withCheckedThrowingContinuation { continuation in
            guard resumer.install(continuation) else { return }
            Task {
                do {
                    resumer.finish(.success(try await operation()))
                } catch {
                    resumer.finish(.failure(error))
                }
            }
        }
    } onCancel: {
        resumer.cancel()
    }
}

/// Resumes one continuation exactly once, whichever of the result or the cancellation arrives first.
private nonisolated final class OnceResumer<T: Sendable>: Sendable {
    private enum State {
        case idle
        case waiting(CheckedContinuation<T, any Error>)
        case cancelledBeforeInstall
        case done
    }

    private let state = OSAllocatedUnfairLock(initialState: State.idle)

    /// Returns `false` when the task was already cancelled. The continuation is then resumed with `CancellationError`.
    func install(_ continuation: CheckedContinuation<T, any Error>) -> Bool {
        let isCancelled = state.withLock { state in
            if case .cancelledBeforeInstall = state {
                state = .done
                return true
            }
            state = .waiting(continuation)
            return false
        }
        if isCancelled { continuation.resume(throwing: CancellationError()) }
        return !isCancelled
    }

    func finish(_ result: Result<T, any Error>) {
        takeContinuation()?.resume(with: result)
    }

    func cancel() {
        let continuation = state.withLock { state -> CheckedContinuation<T, any Error>? in
            switch state {
            case .idle:
                state = .cancelledBeforeInstall
                return nil
            case .waiting(let continuation):
                state = .done
                return continuation
            case .cancelledBeforeInstall, .done:
                return nil
            }
        }
        continuation?.resume(throwing: CancellationError())
    }

    private func takeContinuation() -> CheckedContinuation<T, any Error>? {
        state.withLock { state in
            guard case .waiting(let continuation) = state else { return nil }
            state = .done
            return continuation
        }
    }
}
