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
func probe_Network_PathMonitor_trio_sharing_serial_lane(_ r: Recorder) {
    let monitors = [NWPathMonitor(), NWPathMonitor(), NWPathMonitor()]
    let logs = [Log(), Log(), Log()]
    let queue = DispatchQueue(label: "path.shared")
    for (monitor, log) in zip(monitors, logs) {
        monitor.pathUpdateHandler = { log.add(name($0.status)) }
        monitor.start(queue: queue)
    }
    ProbeRunLoop.run(for: 0.7)
    r.record("reports", logs.map { $0.all })
    monitors.forEach { $0.cancel() }
}
