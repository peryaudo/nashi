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
    static var name: Notification.Name { Notification.Name("probe.NCM.u10.discard") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u10_discarded_and_kept_token(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        _ = center.addObserver(for: Mm.self) { _ in tally.add("discarded") }
        let kept = center.addObserver(for: Mm.self) { _ in tally.add("kept") }
        center.post(Mm())
        r.record("discarded", tally.count("discarded"))
        r.record("kept", tally.count("kept"))
        center.removeObserver(kept)
    }
}
