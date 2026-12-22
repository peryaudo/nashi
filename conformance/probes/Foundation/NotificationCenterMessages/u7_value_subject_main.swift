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
private struct Mm: NotificationCenter.MainActorMessage {
    typealias Subject = Int
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.u7_value_subject_main") }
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
func probe_Foundation_NotificationCenterMessages_u7_value_subject_main(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        Mm.made = 0
        let token = center.addObserver(of: Int.self, for: NotificationCenter.BaseMessageIdentifier<Mm>()) { message in tally.add("got", message.value) }
        center.post(Mm(value: 1))
        center.post(name: Mm.name, object: nil, userInfo: ["v": 2])
        center.post(name: Mm.name, object: NSObject(), userInfo: ["v": 3])
        r.record("values", tally.sorted("got"))
        center.removeObserver(token)
    }
}
