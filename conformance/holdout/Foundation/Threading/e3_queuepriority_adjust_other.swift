// SPDX-License-Identifier: Apache-2.0
// E3: a QueuePriority made from a raw value that is no case's (computed at run time: 10 below the
// least, in gap 3, 10 above the greatest) set as queuePriority of an operation reads back as which
// case and which rawValue.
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

func probe_Foundation_Threading_e3_queuepriority_adjust_other(_ r: Recorder) {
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
    let values = nonCaseValues(cases.map { $0.rawValue }, gap: 2, outside: 10)
    r.record("inputs", values)
    var readBack: [String] = []
    var readRaw: [Int?] = []
    for value in values {
        let operation = Operation()
        if let priority = Operation.QueuePriority(rawValue: value) {
            operation.queuePriority = priority
            readBack.append(priorityName(operation.queuePriority))
            readRaw.append(operation.queuePriority.rawValue)
        } else {
            readBack.append("nil")
            readRaw.append(nil)
        }
    }
    r.record("read_back", readBack)
    r.record("read_back_raw", readRaw)
}
