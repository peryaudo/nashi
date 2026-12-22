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
    static var name: Notification.Name { Notification.Name("probe.NCM.u6_subject_matching_async") }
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
func probe_Foundation_NotificationCenterMessages_u6_subject_matching_async(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let a = Box()
        let b = Box()
        Am.made = 0
        let tokens = [
            center.addObserver(of: a, for: Am.self) { message async in tally.add("a", message.value) },
            center.addObserver(of: b, for: Am.self) { message async in tally.add("b", message.value) },
            center.addObserver(of: Box.self, for: NotificationCenter.BaseMessageIdentifier<Am>()) { message async in tally.add("type", message.value) },
            center.addObserver(of: nil, for: Am.self) { message async in tally.add("nil", message.value) },
        ]
        center.post(Am(value: 1), subject: a)
        center.post(Am(value: 2))
        center.post(name: Am.name, object: a, userInfo: ["v": 3])
        center.post(name: Am.name, object: nil, userInfo: ["v": 4])
        center.post(name: Am.name, object: NSObject(), userInfo: ["v": 5])
        ProbeRunLoop.run(for: 0.3)
        for key in ["a", "b", "type", "nil"] { r.record(key, tally.sorted(key)) }
        for token in tokens { center.removeObserver(token) }
        withExtendedLifetime((a, b)) {}
    }
}
