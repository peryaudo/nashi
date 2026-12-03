// SPDX-License-Identifier: Apache-2.0
// O1: the states and properties of a new Operation().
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

func probe_Foundation_Threading_o1_defaults(_ r: Recorder) {
    let op = Operation()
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
