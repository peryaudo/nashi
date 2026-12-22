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
    typealias Subject = String
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.held.text") }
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
func probe_Foundation_NotificationCenterMessages_text_valued_sender_kind_listening(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        Note.made = 0
        let token = center.addObserver(of: String.self, for: NotificationCenter.BaseMessageIdentifier<Note>()) { message in
            tally.add("got", message.value)
        }
        center.post(name: Note.name, object: "word" as NSString, userInfo: ["v": 31])
        center.post(Note(value: 32))
        center.post(name: Note.name, object: Box(), userInfo: ["v": 33])
        r.record("values", tally.list("got"))
        center.removeObserver(token)
    }
}
