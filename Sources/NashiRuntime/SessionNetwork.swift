// SPDX-License-Identifier: Apache-2.0
// The session's network state, set by `nashi network offline|online` (docs/spec/Network/PathMonitor.md, N1–N4).

#if canImport(Glibc)
import Dispatch
import Glibc

public final class SessionNetwork: @unchecked Sendable {
    public static let shared = SessionNetwork()

    /// Queues the delivery of a change as work of the group. It runs under the lock, so it calls no app code.
    public typealias Observer = @Sendable (_ online: Bool, _ delivery: DispatchGroup) -> Void

    private let lock = DispatchQueue(label: "nashi.session-network")
    private var online = true
    private var observers: [Int: Observer] = [:]
    private var lastObserver = 0

    public var isOnline: Bool { lock.sync { online } }

    /// Registers an observer and hands `initial` the present state before any later change can reach either.
    public func observe(_ observer: @escaping Observer, initial: (_ online: Bool) -> Void) -> Int {
        lock.sync {
            lastObserver += 1
            observers[lastObserver] = observer
            initial(online)
            return lastObserver
        }
    }

    public func removeObserver(_ token: Int) {
        // The closure is released after the lock is left.
        let removed = lock.sync { observers.removeValue(forKey: token) }
        _ = removed
    }

    private func set(online value: Bool) -> DispatchGroup {
        let delivery = DispatchGroup()
        lock.sync {
            guard online != value else { return }
            online = value
            for token in observers.keys.sorted() { observers[token]?(value, delivery) }
        }
        return delivery
    }

    /// Answers a session request on `client`, which it closes, once every delivery of the change has run.
    func answer(_ client: Int32, online: Bool) {
        SessionClock.shared?.openWindow()
        set(online: online).notify(queue: .global()) {
            // Success with an empty payload: a status byte and an eight byte length, all zero.
            let response = [UInt8](repeating: 0, count: 9)
            let written = response.withUnsafeBytes { send(client, $0.baseAddress, $0.count, Int32(MSG_NOSIGNAL)) }
            if written == response.count { NashiCostParts.report() }
            close(client)
        }
    }
}
#endif
