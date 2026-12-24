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
func probe_Network_PathMonitor_utility_lane_receives_report(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    let queue = DispatchQueue(label: "path.utility", qos: .utility, attributes: .concurrent)
    let key = DispatchSpecificKey<Bool>()
    queue.setSpecific(key: key, value: true)
    monitor.pathUpdateHandler = { path in
        log.add(name(path.status) + (DispatchQueue.getSpecific(key: key) == true ? "/given" : "/other"))
    }
    monitor.start(queue: queue)
    r.record("received", ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 0.7))
    ProbeRunLoop.run(for: 0.2)
    r.record("reports", log.all)
    monitor.cancel()
}
