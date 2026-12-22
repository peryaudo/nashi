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
private struct First: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.u5.shared") }
    nonisolated(unsafe) static var made = 0
    nonisolated(unsafe) static var notified = 0
    @MainActor static func makeMessage(_ notification: Notification) -> First? {
        made += 1
        return (notification.userInfo?["v"] as? Int).map { First(value: $0) }
    }
    @MainActor static func makeNotification(_ message: First) -> Notification {
        notified += 1
        return Notification(name: name, object: nil, userInfo: ["v": message.value])
    }
}

@available(iOS 26.0, *)
private struct Second: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.u5.shared") }
    nonisolated(unsafe) static var made = 0
    nonisolated(unsafe) static var notified = 0
    @MainActor static func makeMessage(_ notification: Notification) -> Second? {
        made += 1
        return (notification.userInfo?["v"] as? Int).map { Second(value: $0) }
    }
    @MainActor static func makeNotification(_ message: Second) -> Notification {
        notified += 1
        return Notification(name: name, object: nil, userInfo: ["v": message.value])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u5_two_types_with_one_name(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        First.made = 0
        Second.made = 0
        let a = center.addObserver(for: First.self) { message in tally.add("first", message.value) }
        let b = center.addObserver(for: Second.self) { message in tally.add("second", message.value) }
        center.post(First(value: 5))
        r.record("first", tally.list("first"))
        r.record("second", tally.list("second"))
        r.record("firstMakeMessage", First.made)
        r.record("secondMakeMessage", Second.made)
        center.removeObserver(a)
        center.removeObserver(b)
    }
}
