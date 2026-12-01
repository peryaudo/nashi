// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p3_code_extremes(_ r: Recorder) {
    let codes: [Int] = [0, -1, Int.max, Int.min]
    r.record("codes", codes.map { String(NSError(domain: "probe.NSError.p3_code_extremes", code: $0).code) })
}
