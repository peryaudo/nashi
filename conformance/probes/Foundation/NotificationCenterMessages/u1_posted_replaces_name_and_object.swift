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
private struct Moved: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u1.moved") }
    nonisolated(unsafe) static var other: AnyObject?
    @MainActor static func makeNotification(_ message: Moved) -> Notification {
        Notification(name: Notification.Name("probe.NCM.u1.elsewhere"), object: other)
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u1_posted_replaces_name_and_object(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let box = Box()
        let other = Box()
        Moved.other = other
        let tally = Tally()
        let a = center.addObserver(forName: Moved.name, object: nil, queue: nil) { note in
            tally.add("messageName")
            tally.add("objectIsSubject", (note.object as AnyObject?) === box ? 1 : 0)
            tally.add("objectIsOther", (note.object as AnyObject?) === other ? 1 : 0)
        }
        let b = center.addObserver(forName: Notification.Name("probe.NCM.u1.elsewhere"), object: nil, queue: nil) { _ in
            tally.add("otherName")
        }
        center.post(Moved(), subject: box)
        r.record("messageName", tally.count("messageName"))
        r.record("otherName", tally.count("otherName"))
        r.record("objectIsSubject", tally.list("objectIsSubject"))
        r.record("objectIsOther", tally.list("objectIsOther"))
        center.removeObserver(a)
        center.removeObserver(b)
        Moved.other = nil
    }
}
