// SPDX-License-Identifier: Apache-2.0
// E2 with other inputs: QualityOfService(rawValue:) with each case's raw value gives the case
// back; with other values that are no case's (10 below the least, in the third gap, 10 above the
// greatest): whether the result is nil and what its rawValue reads.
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

func probe_Foundation_Threading_e2_qos_init_rawvalue_other(_ r: Recorder) {
    func nonCaseValues(_ raws: [Int], gap: Int, outside: Int) -> [Int] {
        let sorted = raws.sorted()
        var between: [Int] = []
        for i in 0..<(sorted.count - 1) where sorted[i + 1] - sorted[i] > 1 {
            between.append(sorted[i] + 1)
        }
        let inner = between.isEmpty ? [] : [between[min(gap, between.count - 1)]]
        return [sorted[0] - outside] + inner + [sorted[sorted.count - 1] + outside]
    }
    let cases: [QualityOfService] = [.userInteractive, .userInitiated, .utility, .background, .`default`]
    r.record("round_trip", cases.map { QualityOfService(rawValue: $0.rawValue).map(qosName) ?? "nil" })
    let values = nonCaseValues(cases.map { $0.rawValue }, gap: 2, outside: 10)
    r.record("non_case_inputs", values)
    r.record("non_case_is_nil", values.map { QualityOfService(rawValue: $0) == nil })
    r.record("non_case_raw", values.map { QualityOfService(rawValue: $0)?.rawValue })
}
