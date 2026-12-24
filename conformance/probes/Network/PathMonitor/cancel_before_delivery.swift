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
func probe_Network_PathMonitor_cancel_before_delivery(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    let queue = DispatchQueue(label: "path.pending")
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    queue.suspend()
    monitor.start(queue: queue)
    ProbeRunLoop.run(for: 0.3)
    monitor.cancel()
    r.record("statusBeforeResume", name(monitor.currentPath.status))
    queue.resume()
    ProbeRunLoop.run(for: 0.4)
    r.record("calls", log.all)
    r.record("statusAfterResume", name(monitor.currentPath.status))
}
