// SPDX-License-Identifier: Apache-2.0
// O1 with other inputs: the states and properties of a new instance of a subclass of Operation
// that overrides only main().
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

private func priorityName(_ p: Operation.QueuePriority) -> String {
    switch p {
    case .veryLow: return "veryLow"
    case .low: return "low"
    case .normal: return "normal"
    case .high: return "high"
    case .veryHigh: return "veryHigh"
    @unknown default: return "unknown"
    }
}

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var inside: [Bool] = []
    var completions = 0
    var sawFinished = false
    var flag = false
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

private final class CountOp: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        let current = Thread.current
        let executing = isExecuting
        let finished = isFinished
        box.change {
            box.runs += 1
            box.inside = [current === box.probeThread, executing, finished]
        }
    }
}

func probe_Foundation_Threading_o1_defaults_other(_ r: Recorder) {
    let box = Box()
    let op = CountOp(box: box)
    func shown(_ s: String?) -> String? {
        guard let s else { return nil }
        return s.contains("0x") ? "<contains 0x>" : s
    }
    r.record("states_ready_executing_finished_cancelled", [op.isReady, op.isExecuting, op.isFinished, op.isCancelled])
    r.record("asynchronous_concurrent", [op.isAsynchronous, op.isConcurrent])
    r.record("dependencies_empty", op.dependencies.isEmpty)
    r.record("completion_nil", op.completionBlock == nil)
    r.record("queuePriority", priorityName(op.queuePriority))
    r.record("qualityOfService", qosName(op.qualityOfService))
    r.record("name_is_nil", op.name == nil)
    r.record("name", shown(op.name))
    r.record("threadPriority", op.threadPriority)
}
