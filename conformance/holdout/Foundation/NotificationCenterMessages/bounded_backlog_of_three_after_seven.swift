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
private struct Note: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.held.backlog") }
    nonisolated(unsafe) static var made = 0
    nonisolated(unsafe) static var notified = 0
    static func makeMessage(_ notification: Notification) -> Note? {
        made += 1
        return (notification.userInfo?["v"] as? Int).map { Note(value: $0) }
    }
    static func makeNotification(_ message: Note) -> Notification {
        notified += 1
        return Notification(name: name, object: nil, userInfo: ["v": message.value])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_bounded_backlog_of_three_after_seven(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let messages = center.messages(for: Note.self, bufferSize: 3)
        let consumer = Task.detached {
            var iterator = messages.makeAsyncIterator()
            for value in 20...26 { center.post(Note(value: value)) }
            while let message = await iterator.next(isolation: nil) { tally.add("got", message.value) }
            tally.add("ended")
        }
        ProbeRunLoop.run(for: 0.2)
        consumer.cancel()
        r.record("ended", ProbeRunLoop.run(until: { tally.count("ended") == 1 }, timeout: 0.3))
        r.record("values", tally.list("got"))
    }
}
