// SPDX-License-Identifier: Apache-2.0
// T12: qualityOfService set to userInitiated before start() reads back at once and inside through
// Thread.current; default set on another unstarted thread reads back.
import Foundation
import ProbeKit

private func qosName(_ q: QualityOfService) -> String {
    switch q {
    case .userInteractive: return "userInteractive"
    case .userInitiated: return "userInitiated"
    case .utility: return "utility"
    case .background: return "background"
    case .default: return "default"
    @unknown default: return "unknown"
    }
}

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var inside = ""
    var done = false
    func change(_ body: () -> Void) {
        gate.lock()
        body()
        gate.broadcast()
        gate.unlock()
    }
    func read<T>(_ body: () -> T) -> T {
        gate.lock()
        defer { gate.unlock() }
        return body()
    }
    func waitFor(_ seconds: Double = 0.5, _ predicate: () -> Bool) -> Bool {
        gate.lock()
        defer { gate.unlock() }
        let end = Date(timeIntervalSinceNow: seconds)
        while !predicate() {
            let now = Date()
            if now >= end { break }
            _ = gate.wait(until: min(end, now.addingTimeInterval(0.02)))
        }
        return predicate()
    }
}

func probe_Foundation_Threading_t12_qos_set_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let inside = Thread.current.qualityOfService
        box.change { box.inside = qosName(inside); box.done = true }
    }
    t.qualityOfService = .userInitiated
    let atOnce = qosName(t.qualityOfService)
    t.start()
    let done = box.waitFor { box.done }
    _ = box.waitFor { t.isFinished }
    let other = Thread { }
    other.qualityOfService = .default
    r.record("done", done)
    r.record("at_once", atOnce)
    r.record("inside", box.read { box.inside })
    r.record("other", qosName(other.qualityOfService))
}
