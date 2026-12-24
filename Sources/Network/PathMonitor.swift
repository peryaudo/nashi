// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/Network/PathMonitor.md

public import Dispatch
internal import NashiRuntime

public final class NWPathMonitor: Sendable {
    private let state = State()

    public init() {}

    deinit {
        if let observer = state.lock.sync(execute: { state.observer }) {
            SessionNetwork.shared.removeObserver(observer)
        }
    }

    public final var currentPath: NWPath {
        get { state.lock.sync { state.path } }
        set { nashiUnimplemented("NWPathMonitor.currentPath") }
    }

    @preconcurrency
    public final var pathUpdateHandler: (@Sendable (NWPath) -> Void)? {
        get { state.lock.sync { state.released ? nil : state.handler } }
        set {
            // The old closure is released after the lock is left.
            let old = state.lock.sync {
                let old = state.handler
                state.handler = newValue
                state.released = false
                return old
            }
            _ = old
        }
    }

    public final func start(queue: DispatchQueue) {
        // Serial, so that deliveries and the release of the handler keep their order on a concurrent queue.
        let delivery = DispatchQueue(label: "nashi.network.path-monitor", target: queue)
        let starts = state.lock.sync {
            guard state.delivery == nil, !state.cancelled else { return false }
            state.delivery = delivery
            return true
        }
        guard starts else { return }
        let observer = SessionNetwork.shared.observe({ [weak state] online, group in
            delivery.async(group: group) { [state] in state?.deliver(NWPath(online: online)) }
        }, initial: { online in
            delivery.async { [self] in state.deliver(NWPath(online: online)) }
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
        let (observer, delivery) = state.lock.sync { () -> (Int?, DispatchQueue?) in
            guard !state.cancelled else { return (nil, nil) }
            state.cancelled = true
            guard let delivery = state.delivery else { return (nil, nil) }
            state.path = path
            state.released = true
            return (state.observer, delivery)
        }
        if let observer { SessionNetwork.shared.removeObserver(observer) }
        // Behind the deliveries already queued, which still call the handler.
        delivery?.async { [state] in state.releaseHandler() }
    }

    private final class State: @unchecked Sendable {
        let lock = DispatchQueue(label: "nashi.network.path-monitor.state")
        var path = NWPath(status: .unsatisfied)
        var handler: (@Sendable (NWPath) -> Void)?
        var delivery: DispatchQueue?
        var observer: Int?
        var cancelled = false
        // A cancelled monitor no longer shows its handler, though queued deliveries still call it.
        var released = false

        func deliver(_ newPath: NWPath) {
            let handler = lock.sync {
                path = newPath
                return self.handler
            }
            handler?(newPath)
        }

        func releaseHandler() {
            let old = lock.sync { () -> (@Sendable (NWPath) -> Void)? in
                guard released else { return nil }
                let old = handler
                handler = nil
                return old
            }
            _ = old
        }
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
