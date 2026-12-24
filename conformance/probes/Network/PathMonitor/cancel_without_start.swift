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
func probe_Network_PathMonitor_cancel_without_start(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    monitor.cancel()
    r.record("returned", true)
    ProbeRunLoop.run(for: 0.3)
    r.record("calls", log.all)
    r.record("status", name(monitor.currentPath.status))
    r.record("handlerPresent", monitor.pathUpdateHandler != nil)

    let restarted = NWPathMonitor()
    let restartedLog = Log()
    restarted.cancel()
    restarted.pathUpdateHandler = { restartedLog.add(name($0.status)) }
    restarted.start(queue: DispatchQueue(label: "path.unused"))
    ProbeRunLoop.run(for: 0.3)
    r.record("callsStartedAfterCancel", restartedLog.all)
    r.record("statusStartedAfterCancel", name(restarted.currentPath.status))
    restarted.cancel()
}
