// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Tally: @unchecked Sendable {
    private let lock = NSLock()
    private var hits: [String: [Int]] = [:]
    func add(_ key: String, _ value: Int = 0) {
        lock.lock(); defer { lock.unlock() }
        hits[key, default: []].append(value)
    }
    func count(_ key: String) -> Int { list(key).count }
    func list(_ key: String) -> [Int] {
        lock.lock(); defer { lock.unlock() }
        return hits[key] ?? []
    }
    func sorted(_ key: String) -> [Int] { list(key).sorted() }
}

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.u13") }
    nonisolated(unsafe) static var made = 0
    nonisolated(unsafe) static var notified = 0
    static func makeMessage(_ notification: Notification) -> Am? {
        made += 1
        return (notification.userInfo?["v"] as? Int).map { Am(value: $0) }
    }
    static func makeNotification(_ message: Am) -> Notification {
        notified += 1
        return Notification(name: name, object: nil, userInfo: ["v": message.value])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u13_cancel_ends_waiting_iteration(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        Am.made = 0
        let messages = center.messages(for: Am.self)
        let consumer = Task.detached {
            var iterator = messages.makeAsyncIterator()
            tally.add("ready")
            while let message = await iterator.next(isolation: nil) { tally.add("got", message.value) }
            tally.add("ended")
        }
        ProbeRunLoop.run(until: { tally.count("ready") == 1 }, timeout: 0.3)
        center.post(name: Am.name, object: nil, userInfo: ["v": 1])
        ProbeRunLoop.run(for: 0.1)
        r.record("madeWhileWaiting", Am.made)
        consumer.cancel()
        r.record("ended", ProbeRunLoop.run(until: { tally.count("ended") == 1 }, timeout: 0.3))
        center.post(name: Am.name, object: nil, userInfo: ["v": 2])
        ProbeRunLoop.run(for: 0.05)
        r.record("madeAfterCancel", Am.made)
        r.record("values", tally.list("got"))
    }
}
