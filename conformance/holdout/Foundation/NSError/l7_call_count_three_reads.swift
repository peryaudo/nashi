// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_l7_call_count_three_reads_Counter: @unchecked Sendable {
    var calls = 0
}

struct PE_l7_call_count_three_reads_E: LocalizedError {
    let counter: PE_l7_call_count_three_reads_Counter
    var errorDescription: String? {
        counter.calls += 1
        return "L7-DESC"
    }
}

func probe_Foundation_NSError_l7_call_count_three_reads(_ r: Recorder) {
    let counter = PE_l7_call_count_three_reads_Counter()
    let n = PE_l7_call_count_three_reads_E(counter: counter) as NSError
    r.record("after_cast", counter.calls)
    var texts: [String] = []
    var counts: [Int] = []
    for _ in 0..<3 {
        texts.append(n.localizedDescription)
        counts.append(counter.calls)
    }
    r.record("texts", texts)
    r.record("after_reads", counts)
}
