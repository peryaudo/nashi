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
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.u5_notification_reaches_main_observers") }
    nonisolated(unsafe) static var made = 0
    nonisolated(unsafe) static var notified = 0
    @MainActor static func makeMessage(_ notification: Notification) -> Mm? {
        made += 1
        return (notification.userInfo?["v"] as? Int).map { Mm(value: $0) }
    }
    @MainActor static func makeNotification(_ message: Mm) -> Notification {
        notified += 1
        return Notification(name: name, object: nil, userInfo: ["v": message.value])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u5_notification_reaches_main_observers(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        Mm.made = 0
        let a = center.addObserver(for: Mm.self) { message in tally.add("message", message.value) }
        let b = center.addObserver(forName: Mm.name, object: nil, queue: nil) { _ in tally.add("notification") }
        center.post(name: Mm.name, object: nil, userInfo: ["v": 7])
        center.post(name: Mm.name, object: nil, userInfo: ["other": 1])
        center.post(name: Mm.name, object: nil)
        r.record("messageValues", tally.sorted("message"))
        r.record("notificationCount", tally.count("notification"))
        r.record("makeMessageCalls", Mm.made)
        center.removeObserver(a)
        center.removeObserver(b)
    }
}
