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
func probe_Foundation_NotificationCenterMessages_u13_buffer_keeps_bounded_count(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let one = center.messages(for: Am.self, bufferSize: 1)
        let two = center.messages(for: Am.self, bufferSize: 2)
        let consumers = [
            Task.detached {
                var iterator = one.makeAsyncIterator()
                tally.add("ready")
                while let message = await iterator.next(isolation: nil) { tally.add("one", message.value) }
                tally.add("ended")
            },
            Task.detached {
                var iterator = two.makeAsyncIterator()
                tally.add("ready")
                while let message = await iterator.next(isolation: nil) { tally.add("two", message.value) }
                tally.add("ended")
            },
        ]
        r.record("ready", ProbeRunLoop.run(until: { tally.count("ready") == 2 }, timeout: 0.3))
        for value in 1...3 { center.post(Am(value: value)) }
        ProbeRunLoop.run(for: 0.2)
        for consumer in consumers { consumer.cancel() }
        r.record("ended", ProbeRunLoop.run(until: { tally.count("ended") == 2 }, timeout: 0.3))
        r.record("sizeOne", tally.list("one"))
        r.record("sizeTwo", tally.list("two"))
    }
}
