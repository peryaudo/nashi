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
func probe_Network_PathMonitor_state_after_cancel(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    monitor.start(queue: DispatchQueue(label: "path.cancelled"))
    ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 0.6)
    let before = log.all.count
    monitor.cancel()
    r.record("status", name(monitor.currentPath.status))
    r.record("handlerPresent", monitor.pathUpdateHandler != nil)
    ProbeRunLoop.run(for: 0.3)
    r.record("laterCalls", log.all.count - before)
    r.record("statusLater", name(monitor.currentPath.status))

    let replacementLog = Log()
    monitor.pathUpdateHandler = { replacementLog.add(name($0.status)) }
    r.record("replacementPresent", monitor.pathUpdateHandler != nil)
    ProbeRunLoop.run(for: 0.2)
    r.record("replacementCalls", replacementLog.all)
}
