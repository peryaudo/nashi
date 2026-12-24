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
func probe_Network_PathMonitor_first_delivery_count(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    let queue = DispatchQueue(label: "path.first")
    monitor.pathUpdateHandler = { log.add(name($0.status)) }
    monitor.start(queue: queue)
    let droppedLog = Log()
    autoreleasepool {
        let dropped = NWPathMonitor()
        dropped.pathUpdateHandler = { [weak dropped] path in
            droppedLog.add(name(path.status))
            droppedLog.add(dropped == nil ? "monitorGone" : "monitorAlive")
            dropped?.cancel()
        }
        dropped.start(queue: DispatchQueue(label: "path.dropped"))
    }
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", log.all)
    r.record("releasedMonitorCalls", droppedLog.all)
    monitor.cancel()
}
