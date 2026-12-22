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
func probe_Foundation_NotificationCenterMessages_u13_sequence_subject_matching(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let a = Box()
        let b = Box()
        let ofA = center.messages(of: a, for: Am.self)
        let ofType = center.messages(of: Box.self, for: NotificationCenter.BaseMessageIdentifier<Am>())
        let ofAny = center.messages(of: nil, for: Am.self)
        let consumers = [
            Task.detached {
                var iterator = ofA.makeAsyncIterator()
                tally.add("ready")
                while let message = await iterator.next(isolation: nil) { tally.add("a", message.value) }
                tally.add("ended")
            },
            Task.detached {
                var iterator = ofType.makeAsyncIterator()
                tally.add("ready")
                while let message = await iterator.next(isolation: nil) { tally.add("type", message.value) }
                tally.add("ended")
            },
            Task.detached {
                var iterator = ofAny.makeAsyncIterator()
                tally.add("ready")
                while let message = await iterator.next(isolation: nil) { tally.add("any", message.value) }
                tally.add("ended")
            },
        ]
        r.record("ready", ProbeRunLoop.run(until: { tally.count("ready") == 3 }, timeout: 0.3))
        center.post(Am(value: 1), subject: a)
        center.post(Am(value: 2), subject: b)
        center.post(Am(value: 3))
        ProbeRunLoop.run(for: 0.2)
        for consumer in consumers { consumer.cancel() }
        r.record("ended", ProbeRunLoop.run(until: { tally.count("ended") == 3 }, timeout: 0.3))
        for key in ["a", "type", "any"] { r.record(key, tally.list(key)) }
        withExtendedLifetime((a, b)) {}
    }
}
