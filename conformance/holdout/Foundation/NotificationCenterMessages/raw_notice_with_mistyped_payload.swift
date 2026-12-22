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
private struct Note: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.held.mistyped") }
    nonisolated(unsafe) static var made = 0
    nonisolated(unsafe) static var notified = 0
    @MainActor static func makeMessage(_ notification: Notification) -> Note? {
        made += 1
        return (notification.userInfo?["v"] as? Int).map { Note(value: $0) }
    }
    @MainActor static func makeNotification(_ message: Note) -> Notification {
        notified += 1
        return Notification(name: name, object: nil, userInfo: ["v": message.value])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_raw_notice_with_mistyped_payload(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        Note.made = 0
        let one = center.addObserver(for: Note.self) { message in tally.add("one", message.value) }
        let two = center.addObserver(for: Note.self) { message in tally.add("two", message.value) }
        center.post(name: Note.name, object: nil, userInfo: ["v": "nine"])
        center.post(name: Note.name, object: nil, userInfo: ["v": 9])
        r.record("one", tally.list("one"))
        r.record("two", tally.list("two"))
        r.record("conversions", Note.made)
        center.removeObserver(one)
        center.removeObserver(two)
    }
}
