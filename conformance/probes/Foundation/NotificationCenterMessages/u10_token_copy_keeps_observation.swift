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
    static var name: Notification.Name { Notification.Name("probe.NCM.u10.copy") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u10_token_copy_keeps_observation(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        var original: NotificationCenter.ObservationToken? = center.addObserver(for: Mm.self) { _ in tally.add("got") }
        var copy = original
        original = nil
        center.post(Mm())
        r.record("originalDropped", tally.count("got"))
        withExtendedLifetime(copy) {}
        copy = nil
        center.post(Mm())
        r.record("bothDropped", tally.count("got"))
        withExtendedLifetime((original, copy)) {}
    }
}
