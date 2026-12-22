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

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Int
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.u7_value_subject_async") }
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
func probe_Foundation_NotificationCenterMessages_u7_value_subject_async(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        Am.made = 0
        let token = center.addObserver(of: Int.self, for: NotificationCenter.BaseMessageIdentifier<Am>()) { message async in tally.add("got", message.value) }
        center.post(Am(value: 1))
        center.post(name: Am.name, object: nil, userInfo: ["v": 2])
        center.post(name: Am.name, object: NSObject(), userInfo: ["v": 3])
        ProbeRunLoop.run(for: 0.2)
        r.record("values", tally.sorted("got"))
        center.removeObserver(token)
    }
}
