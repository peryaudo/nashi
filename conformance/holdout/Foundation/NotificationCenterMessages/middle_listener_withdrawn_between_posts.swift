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
private struct Note: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.held.middle") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_middle_listener_withdrawn_between_posts(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let foreign = NotificationCenter()
        let tally = Tally()
        var tokens: [NotificationCenter.ObservationToken] = []
        for index in 0..<3 {
            tokens.append(center.addObserver(for: Note.self) { message in tally.add("slot\(index)", message.value) })
        }
        center.post(Note(value: 1))
        foreign.removeObserver(tokens[0])
        center.removeObserver(tokens[1])
        center.post(Note(value: 2))
        center.removeObserver(tokens[1])
        center.post(Note(value: 3))
        for key in ["slot0", "slot1", "slot2"] { r.record(key, tally.list(key)) }
        center.removeObserver(tokens[0])
        center.removeObserver(tokens[2])
    }
}
