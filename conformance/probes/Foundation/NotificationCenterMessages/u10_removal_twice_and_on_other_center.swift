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
    static var name: Notification.Name { Notification.Name("probe.NCM.u10.remove") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u10_removal_twice_and_on_other_center(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let other = NotificationCenter()
        let tally = Tally()
        let first = center.addObserver(for: Mm.self) { _ in tally.add("first") }
        let second = center.addObserver(for: Mm.self) { _ in tally.add("second") }
        other.removeObserver(first)
        center.post(Mm())
        r.record("afterOtherCenter", tally.count("first"))
        center.removeObserver(first)
        center.removeObserver(first)
        center.post(Mm())
        r.record("removedAfterTwoRemovals", tally.count("first"))
        r.record("untouched", tally.count("second"))
        center.removeObserver(second)
    }
}
