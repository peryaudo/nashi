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
    static var name: Notification.Name { Notification.Name("probe.NCM.u10.pending") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u10_async_removal_before_observer_starts(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let tally = Tally()
        var centers: [NotificationCenter] = []
        var tokens: [NotificationCenter.ObservationToken] = []
        for _ in 0..<10 {
            let center = NotificationCenter()
            let removed = center.addObserver(for: Am.self) { @MainActor (_: Am) async -> Void in tally.add("removed") }
            let kept = center.addObserver(for: Am.self) { @MainActor (_: Am) async -> Void in tally.add("kept") }
            center.post(Am())
            center.removeObserver(removed)
            centers.append(center)
            tokens.append(kept)
        }
        r.record("callsBeforeYielding", tally.count("removed"))
        ProbeRunLoop.run(until: { tally.count("kept") == 10 }, timeout: 0.4)
        ProbeRunLoop.run(for: 0.2)
        r.record("removedCalls", tally.count("removed"))
        r.record("keptCalls", tally.count("kept"))
        for (center, token) in zip(centers, tokens) { center.removeObserver(token) }
    }
}
