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
func probe_Network_PathMonitor_immediately_stopped_then_inspected(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    let queue = DispatchQueue(label: "path.brief")
    queue.suspend()
    monitor.start(queue: queue)
    monitor.cancel()
    queue.resume()
    ProbeRunLoop.run(for: 0.3)
    r.record("calls", log.all)
    r.record("status", name(monitor.currentPath.status))
    r.record("handlerPresent", monitor.pathUpdateHandler != nil)
}
