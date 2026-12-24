// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import ProbeKit

private final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var entries: [String] = []
    func add(_ entry: String) {
        lock.lock()
        defer { lock.unlock() }
        entries.append(entry)
    }
    var all: [String] {
        lock.lock()
        defer { lock.unlock() }
        return entries
    }
}

private func name(_ status: NWPath.Status) -> String {
    switch status {
    case .satisfied: return "satisfied"
    case .unsatisfied: return "unsatisfied"
    case .requiresConnection: return "requiresConnection"
    @unknown default: return "other"
    }
}

@MainActor
func probe_Network_PathMonitor_start_twice_other_queue(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    let first = DispatchQueue(label: "path.one")
    let second = DispatchQueue(label: "path.two")
    let key = DispatchSpecificKey<String>()
    first.setSpecific(key: key, value: "first")
    second.setSpecific(key: key, value: "second")
    monitor.pathUpdateHandler = { _ in log.add(DispatchQueue.getSpecific(key: key) ?? "other") }
    monitor.start(queue: first)
    ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 0.3)
    let before = log.all.count
    monitor.start(queue: second)
    r.record("returned", true)
    ProbeRunLoop.run(for: 0.4)
    r.record("queuesBefore", Array(log.all.prefix(before)))
    r.record("queuesAfter", Array(log.all.dropFirst(before)))
    monitor.cancel()
}
