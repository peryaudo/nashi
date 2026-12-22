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
func probe_Foundation_NotificationCenterMessages_machine_heat_notice_without_sender(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let heat = ProcessInfo.ThermalStateDidChangeMessage.self
        let low = ProcessInfo.PowerStateDidChangeMessage.self
        let first = center.addObserver(of: ProcessInfo.self, for: .thermalStateDidChange) { _ async in tally.add("heat") }
        let second = center.addObserver(of: ProcessInfo.processInfo, for: .powerStateDidChange) { _ async in tally.add("low") }
        center.post(name: heat.name, object: nil)
        center.post(name: low.name, object: nil)
        center.post(name: heat.name, object: NSObject())
        ProbeRunLoop.run(for: 0.2)
        r.record("heat", tally.count("heat"))
        r.record("low", tally.count("low"))
        center.removeObserver(first)
        center.removeObserver(second)
    }
}
