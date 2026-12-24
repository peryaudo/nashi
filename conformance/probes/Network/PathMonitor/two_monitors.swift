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
func probe_Network_PathMonitor_two_monitors(_ r: Recorder) {
    let first = NWPathMonitor()
    let second = NWPathMonitor()
    let firstLog = Log()
    let secondLog = Log()
    first.pathUpdateHandler = { firstLog.add(name($0.status)) }
    second.pathUpdateHandler = { secondLog.add(name($0.status)) }
    first.start(queue: DispatchQueue(label: "path.a"))
    second.start(queue: DispatchQueue(label: "path.b"))
    ProbeRunLoop.run(for: 0.8)
    r.record("first", firstLog.all)
    r.record("second", secondLog.all)
    first.cancel()
    second.cancel()
}
