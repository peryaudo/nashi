// SPDX-License-Identifier: Apache-2.0

// What another framework target asks of the renderer for its scenes and for its mounted properties.
import Dispatch

/// A scene that changes what the windows of its content scene show.
public protocol ViewTransformingScene {
    @MainActor var transformedScene: Any { get }
    @MainActor func transform(view: Any) -> Any
}

/// Storage of a mounted property whose changes are drawn in a transaction of its own.
public protocol TransactionalMountStorage: ExternalMountStorage {
    @MainActor var changeTransaction: Any? { get }
}

/// The changes told of off the main thread by one maker, which reach the main thread together: a view
/// is not drawn between two of them, which may bring different transactions.
public final class ExternalChanges: @unchecked Sendable {
    private struct Change {
        let apply: @MainActor @Sendable () -> Void
        let draw: @MainActor @Sendable () -> Void
    }
    @TaskLocal private static var collecting: ExternalChanges?
    private var changes: [Change] = []

    public static func together(_ body: () -> Void) {
        let batch = ExternalChanges()
        $collecting.withValue(batch) { body() }
        deliver(batch.changes)
    }

    /// Called off the main thread.
    public static func deliver(apply: @escaping @MainActor @Sendable () -> Void,
                               draw: @escaping @MainActor @Sendable () -> Void) {
        let change = Change(apply: apply, draw: draw)
        if let collecting { collecting.changes.append(change) } else { deliver([change]) }
    }

    private static func deliver(_ changes: [Change]) {
        guard !changes.isEmpty else { return }
        DispatchQueue.main.async {
            MainActor.assumeIsolated {
                for change in changes { change.apply() }
                for change in changes { change.draw() }
            }
        }
    }
}
