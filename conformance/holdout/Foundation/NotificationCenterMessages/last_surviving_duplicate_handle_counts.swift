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
private struct Note: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.held.handles") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_last_surviving_duplicate_handle_counts(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        var handles: [NotificationCenter.ObservationToken] = []
        do {
            let token = center.addObserver(for: Note.self) { _ async in tally.add("got") }
            handles = [token, token, token]
        }
        handles.removeLast()
        handles.removeFirst()
        center.post(Note())
        ProbeRunLoop.run(for: 0.15)
        r.record("oneLeft", tally.count("got"))
        handles.removeAll()
        center.post(Note())
        ProbeRunLoop.run(for: 0.15)
        r.record("noneLeft", tally.count("got"))
    }
}
