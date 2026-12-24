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
func probe_Network_PathMonitor_start_after_cancel(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    let queue = DispatchQueue(label: "path.restart")
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    monitor.start(queue: queue)
    ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 0.3)
    let before = log.all.count
    monitor.cancel()
    monitor.start(queue: queue)
    r.record("returned", true)
    ProbeRunLoop.run(for: 0.4)
    r.record("callsAfterRestart", log.all.count - before)
    r.record("status", name(monitor.currentPath.status))
    monitor.cancel()
}
