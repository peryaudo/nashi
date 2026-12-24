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
func probe_Network_PathMonitor_handler_set_after_start(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    monitor.start(queue: DispatchQueue(label: "path.late"))
    let held = NWPathMonitor()
    let heldLog = Log()
    let heldQueue = DispatchQueue(label: "path.held")
    heldQueue.suspend()
    held.start(queue: heldQueue)
    ProbeRunLoop.run(for: 0.4)
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    held.pathUpdateHandler = { heldLog.add(name($0.status)) }
    heldQueue.resume()
    ProbeRunLoop.run(for: 0.4)
    r.record("calls", log.all)
    r.record("status", name(monitor.currentPath.status))
    r.record("callsWhenSetWhileQueued", heldLog.all)
    monitor.cancel()
    held.cancel()
}
