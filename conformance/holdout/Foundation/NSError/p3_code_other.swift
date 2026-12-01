// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p3_code_other(_ r: Recorder) {
    let codes: [Int] = [1, Int.max - 1, Int.min + 1, 9_007_199_254_740_993]
    r.record("codes", codes.map { String(NSError(domain: "probe.NSError.p3_code_other", code: $0).code) })
}
