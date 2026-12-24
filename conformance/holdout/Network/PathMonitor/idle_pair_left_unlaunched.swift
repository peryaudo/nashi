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
func probe_Network_PathMonitor_idle_pair_left_unlaunched(_ r: Recorder) {
    let first = NWPathMonitor()
    let second = NWPathMonitor()
    let log = Log()
    second.pathUpdateHandler = { log.add(name($0.status)) }
    ProbeRunLoop.run(for: 0.2)
    r.record("statuses", [name(first.currentPath.status), name(second.currentPath.status)])
    r.record("calls", log.all.count)
}
