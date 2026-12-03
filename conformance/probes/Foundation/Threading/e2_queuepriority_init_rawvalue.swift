// SPDX-License-Identifier: Apache-2.0
// E2: Operation.QueuePriority(rawValue:) with each case's raw value gives the case back; with
// values that are no case's (below the least, between two adjacent, above the greatest, computed
// from the raw values read at run time): whether the result is nil and what its rawValue reads.
import Foundation
import ProbeKit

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

func probe_Foundation_Threading_e2_queuepriority_init_rawvalue(_ r: Recorder) {
    func nonCaseValues(_ raws: [Int], gap: Int, outside: Int) -> [Int] {
        let sorted = raws.sorted()
        var between: [Int] = []
        for i in 0..<(sorted.count - 1) where sorted[i + 1] - sorted[i] > 1 {
            between.append(sorted[i] + 1)
        }
        let inner = between.isEmpty ? [] : [between[min(gap, between.count - 1)]]
        return [sorted[0] - outside] + inner + [sorted[sorted.count - 1] + outside]
    }
    let cases: [Operation.QueuePriority] = [.veryLow, .low, .normal, .high, .veryHigh]
    r.record("round_trip", cases.map { Operation.QueuePriority(rawValue: $0.rawValue).map(priorityName) ?? "nil" })
    let values = nonCaseValues(cases.map { $0.rawValue }, gap: 0, outside: 1)
    r.record("non_case_inputs", values)
    r.record("non_case_is_nil", values.map { Operation.QueuePriority(rawValue: $0) == nil })
    r.record("non_case_raw", values.map { Operation.QueuePriority(rawValue: $0)?.rawValue })
}
