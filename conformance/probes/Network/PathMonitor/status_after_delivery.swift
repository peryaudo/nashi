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
func probe_Network_PathMonitor_status_after_delivery(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    let queue = DispatchQueue(label: "path.status")
    monitor.pathUpdateHandler = { [monitor] path in
        log.add(name(path.status))
        log.add(name(monitor.currentPath.status))
    }
    queue.suspend()
    monitor.start(queue: queue)
    r.record("atReturn", name(monitor.currentPath.status))
    queue.resume()
    ProbeRunLoop.run(until: { log.all.count >= 2 }, timeout: 0.6)
    r.record("argumentAndCurrentInHandler", Array(log.all.prefix(2)))
    r.record("afterDelivery", name(monitor.currentPath.status))
    let idle = NWPathMonitor()
    r.record("idleBeforeAssignment", name(idle.currentPath.status))
    idle.currentPath = monitor.currentPath
    r.record("idleAfterAssignment", name(idle.currentPath.status))
    monitor.cancel()
    monitor.pathUpdateHandler = nil
}
