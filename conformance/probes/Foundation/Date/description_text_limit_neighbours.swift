// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_text_limit_neighbours(_ r: Recorder) {
    let to2001 = 978_307_200.0
    let upper = 183_882_168_921_600.0 - to2001
    let lower = -184_303_902_528_000.0 - to2001
    let offsets: [Double] = [-1e10, -86_400, -1, 1, 86_400, 1e10]
    r.record("upper", offsets.map { Date(timeIntervalSinceReferenceDate: upper + $0).description })
    r.record("lower", offsets.map { Date(timeIntervalSinceReferenceDate: lower + $0).description })
    r.record("memoUpper", [1.8388e14, 1.8389e14].map { Date(timeIntervalSinceReferenceDate: $0 - to2001).description })
    r.record("memoLower", [-1.8430e14, -1.8431e14].map { Date(timeIntervalSinceReferenceDate: $0 - to2001).description })
}
