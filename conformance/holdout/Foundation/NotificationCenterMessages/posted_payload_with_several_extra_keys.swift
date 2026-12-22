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
    static var name: Notification.Name { Notification.Name("probe.NCM.held.keys") }
    @MainActor static func makeNotification(_ message: Note) -> Notification {
        Notification(name: name, object: nil, userInfo: ["alpha": 3, "beta": 8])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_posted_payload_with_several_extra_keys(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let subject = Box()
        let tally = Tally()
        let token = center.addObserver(forName: Note.name, object: subject, queue: nil) { note in
            tally.add("keys", note.userInfo?.count ?? -1)
            tally.add("alpha", note.userInfo?["alpha"] as? Int ?? -1)
            tally.add("beta", note.userInfo?["beta"] as? Int ?? -1)
        }
        center.post(Note(), subject: subject)
        center.post(Note(), subject: subject)
        r.record("keys", tally.list("keys"))
        r.record("alpha", tally.list("alpha"))
        r.record("beta", tally.list("beta"))
        center.removeObserver(token)
    }
}
