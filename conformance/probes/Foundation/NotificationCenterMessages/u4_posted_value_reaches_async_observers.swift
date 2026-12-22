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
    static var name: Notification.Name { Notification.Name("probe.NCM.u4.async") }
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
func probe_Foundation_NotificationCenterMessages_u4_posted_value_reaches_async_observers(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        for observers in 0...2 {
            let center = NotificationCenter()
            let tally = Tally()
            Am.made = 0
            Am.notified = 0
            var tokens: [NotificationCenter.ObservationToken] = []
            for index in 0..<observers {
                tokens.append(center.addObserver(for: Am.self) { message async in
                    tally.add("got\(index)", message.value)
                })
            }
            center.post(Am(value: 42))
            ProbeRunLoop.run(for: 0.1)
            r.record("first\(observers)", tally.list("got0"))
            r.record("second\(observers)", tally.list("got1"))
            r.record("makeMessage\(observers)", Am.made)
            r.record("makeNotification\(observers)", Am.notified)
            for token in tokens { center.removeObserver(token) }
        }
    }
}
