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
    static var name: Notification.Name { Notification.Name("probe.NCM.u10.async") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u10_async_observation_ends(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        _ = center.addObserver(for: Am.self) { _ async in tally.add("discarded") }
        let removed = center.addObserver(for: Am.self) { _ async in tally.add("removed") }
        let kept = center.addObserver(for: Am.self) { _ async in tally.add("kept") }
        center.removeObserver(removed)
        center.post(Am())
        ProbeRunLoop.run(for: 0.2)
        r.record("discarded", tally.count("discarded"))
        r.record("removed", tally.count("removed"))
        r.record("kept", tally.count("kept"))
        center.removeObserver(kept)
    }
}
