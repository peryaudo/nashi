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

func probe_Network_PathMonitor_delivery_queue(_ r: Recorder) {
    let monitor = NWPathMonitor()
    let log = Log()
    let queue = DispatchQueue(label: "path.queue")
    let key = DispatchSpecificKey<Int>()
    queue.setSpecific(key: key, value: 7)
    monitor.pathUpdateHandler = { _ in
        log.add(DispatchQueue.getSpecific(key: key) == 7 ? "given" : "other")
    }
    var countAtReturn = -1
    queue.sync {
        monitor.start(queue: queue)
        countAtReturn = log.all.count
    }
    r.record("callsBeforeStartReturned", countAtReturn)
    ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 0.6)
    r.record("queues", Array(log.all.prefix(1)))
    monitor.cancel()
}
