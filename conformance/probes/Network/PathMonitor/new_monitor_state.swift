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
func probe_Network_PathMonitor_new_monitor_state(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    r.record("handlerPresentAtCreation", monitor.pathUpdateHandler != nil)
    r.record("status", name(monitor.currentPath.status))
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    ProbeRunLoop.run(for: 0.3)
    r.record("callsWithoutStart", log.all)
    r.record("statusLater", name(monitor.currentPath.status))
}
