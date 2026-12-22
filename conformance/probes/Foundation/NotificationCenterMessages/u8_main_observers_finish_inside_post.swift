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
    static var name: Notification.Name { Notification.Name("probe.NCM.u8.main") }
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
func probe_Foundation_NotificationCenterMessages_u8_main_observers_finish_inside_post(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        for notificationFirst in [false, true] {
            let center = NotificationCenter()
            let tally = Tally()
            Mm.made = 0
            let key = notificationFirst ? "notificationFirst" : "messageFirst"
            var tokens: [NotificationCenter.ObservationToken] = []
            var block: (any NSObjectProtocol)?
            func addBlock() {
                block = center.addObserver(forName: Mm.name, object: nil, queue: nil) { _ in tally.add("block") }
            }
            if notificationFirst { addBlock() }
            tokens.append(center.addObserver(for: Mm.self) { _ in tally.add("message", Thread.isMainThread ? 1 : 0) })
            if !notificationFirst { addBlock() }
            center.post(Mm(value: 1))
            r.record(key + "MessageOnMain", tally.list("message"))
            r.record(key + "Block", tally.count("block"))
            center.post(name: Mm.name, object: nil, userInfo: ["v": 2])
            r.record(key + "MessageAfterNotification", tally.list("message"))
            for token in tokens { center.removeObserver(token) }
            if let block { center.removeObserver(block) }
        }
    }
}
