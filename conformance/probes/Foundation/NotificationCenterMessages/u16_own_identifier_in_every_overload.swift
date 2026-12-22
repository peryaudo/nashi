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
    static var name: Notification.Name { Notification.Name("probe.NCM.u16.main") }
}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u16.async") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u16_own_identifier_in_every_overload(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let box = Box()
        let mainID = NotificationCenter.BaseMessageIdentifier<Mm>()
        let laterID = NotificationCenter.BaseMessageIdentifier<Am>()
        let tokens = [
            center.addObserver(of: box, for: mainID) { _ in tally.add("mainInstance") },
            center.addObserver(of: Box.self, for: mainID) { _ in tally.add("mainType") },
            center.addObserver(of: box, for: laterID) { _ async in tally.add("asyncInstance") },
            center.addObserver(of: Box.self, for: laterID) { _ async in tally.add("asyncType") },
        ]
        let instance = center.messages(of: box, for: laterID)
        let type = center.messages(of: Box.self, for: laterID)
        let consumers = [
            Task.detached {
                var iterator = instance.makeAsyncIterator()
                tally.add("ready")
                while await iterator.next(isolation: nil) != nil { tally.add("sequenceInstance") }
            },
            Task.detached {
                var iterator = type.makeAsyncIterator()
                tally.add("ready")
                while await iterator.next(isolation: nil) != nil { tally.add("sequenceType") }
            },
        ]
        ProbeRunLoop.run(until: { tally.count("ready") == 2 }, timeout: 0.3)
        center.post(Mm(), subject: box)
        center.post(Am(), subject: box)
        ProbeRunLoop.run(for: 0.2)
        for consumer in consumers { consumer.cancel() }
        for key in ["mainInstance", "mainType", "asyncInstance", "asyncType", "sequenceInstance", "sequenceType"] {
            r.record(key, tally.count(key))
        }
        for token in tokens { center.removeObserver(token) }
        withExtendedLifetime(box) {}
    }
}
