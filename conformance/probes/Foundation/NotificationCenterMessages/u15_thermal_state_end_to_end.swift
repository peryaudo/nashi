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

@MainActor
func probe_Foundation_NotificationCenterMessages_u15_thermal_state_end_to_end(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let subject = ProcessInfo.processInfo
        let byIdentifier = center.addObserver(of: ProcessInfo.self, for: .thermalStateDidChange) { _ async in tally.add("identifier") }
        let byType = center.addObserver(for: ProcessInfo.ThermalStateDidChangeMessage.self) { _ async in tally.add("type") }
        let identity = ObjectIdentifier(subject)
        let block = center.addObserver(forName: ProcessInfo.ThermalStateDidChangeMessage.name, object: nil, queue: nil) { note in
            tally.add("block", (note.object as AnyObject?).map { ObjectIdentifier($0) } == identity ? 1 : 0)
        }
        center.post(name: ProcessInfo.ThermalStateDidChangeMessage.name, object: subject)
        ProbeRunLoop.run(for: 0.15)
        r.record("identifierFromNotification", tally.count("identifier"))
        r.record("typeFromNotification", tally.count("type"))
        center.post(ProcessInfo.ThermalStateDidChangeMessage(), subject: subject)
        ProbeRunLoop.run(for: 0.15)
        r.record("identifierTotal", tally.count("identifier"))
        r.record("typeTotal", tally.count("type"))
        r.record("blockSubjectMatches", tally.list("block"))
        center.removeObserver(byIdentifier)
        center.removeObserver(byType)
        center.removeObserver(block)
    }
}
