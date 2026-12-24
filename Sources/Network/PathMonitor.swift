// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/Network/PathMonitor.md

public import Dispatch
internal import NashiRuntime

public final class NWPathMonitor: Sendable {
    private let state = State()

    public init() {}

    public final var queue: DispatchQueue? {
        nashiUnimplemented("NWPathMonitor.queue")
    }

    public final var currentPath: NWPath {
        get { state.lock.sync { state.path } }
        set { state.lock.sync { state.path = newValue } }
    }

    @preconcurrency
    public final var pathUpdateHandler: (@Sendable (NWPath) -> Void)? {
        get { state.lock.sync { state.handler } }
        set {
            // The old closure is released after the lock is left.
            let old = state.lock.sync {
                let old = state.handler
                state.handler = newValue
                return old
            }
            _ = old
        }
    }

    public final func start(queue: DispatchQueue) {
        // Serial, so that deliveries keep their order on a concurrent queue.
        let delivery = DispatchQueue(label: "nashi.network.path-monitor", target: queue)
        let starts = state.lock.sync {
            guard state.delivery == nil else { return false }
            state.delivery = delivery
            return true
        }
        guard starts else { return }
        // The observer keeps a started monitor alive until it is cancelled.
        let observer = SessionNetwork.shared.observe({ [self] online, group in
            queueDelivery(online: online, on: delivery, group: group)
        }, initial: { online in
            queueDelivery(online: online, on: delivery, group: nil)
        })
        let cancelled = state.lock.sync {
            state.observer = observer
            return state.cancelled
        }
        // A cancel between the two locks did not see the observer.
        if cancelled { SessionNetwork.shared.removeObserver(observer) }
    }

    public final func cancel() {
        let path = NWPath(online: SessionNetwork.shared.isOnline)
        // Cancelling a monitor that was never started changes nothing.
        let (observer, handler) = state.lock.sync { () -> (Int?, (@Sendable (NWPath) -> Void)?) in
            guard state.delivery != nil, !state.cancelled else { return (nil, nil) }
            state.cancelled = true
            state.path = path
            let handler = state.handler
            state.handler = nil
            return (state.observer, handler)
        }
        if let observer { SessionNetwork.shared.removeObserver(observer) }
        _ = handler
    }

    // The handler is the one set when the delivery is queued, not when it runs.
    private func queueDelivery(online: Bool, on queue: DispatchQueue, group: DispatchGroup?) {
        let handler = state.lock.sync { state.handler }
        let path = NWPath(online: online)
        queue.async(group: group) { [self] in
            state.lock.sync {
                if !state.cancelled { state.path = path }
            }
            handler?(path)
        }
    }

    private final class State: @unchecked Sendable {
        let lock = DispatchQueue(label: "nashi.network.path-monitor.state")
        var path = NWPath(status: .unsatisfied)
        var handler: (@Sendable (NWPath) -> Void)?
        var delivery: DispatchQueue?
        var observer: Int?
        var cancelled = false
    }
}

extension NWPathMonitor: AsyncSequence {
    public struct Iterator: AsyncIteratorProtocol {
        public mutating func next() async -> NWPath? {
            nashiUnimplemented("NWPathMonitor.Iterator.next")
        }
    }

    public func makeAsyncIterator() -> Iterator {
        nashiUnimplemented("NWPathMonitor.makeAsyncIterator")
    }
}

public struct NWPath: Sendable {
    public enum Status: Equatable, Hashable, Sendable {
        case satisfied
        case unsatisfied
        case requiresConnection
    }

    public let status: Status

    fileprivate init(status: Status) {
        self.status = status
    }

    fileprivate init(online: Bool) {
        self.init(status: online ? .satisfied : .unsatisfied)
    }
}

extension NWPath: Equatable {
    public static func == (lhs: NWPath, rhs: NWPath) -> Bool {
        nashiUnimplemented("NWPath.==")
    }
}

extension NWPath: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("NWPath.debugDescription")
    }
}

extension NWPathMonitor: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("NWPathMonitor.debugDescription")
    }
}
