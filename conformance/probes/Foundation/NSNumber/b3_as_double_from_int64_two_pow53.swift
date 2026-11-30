// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b3_as_double_from_int64_two_pow53(_ r: Recorder) {
    func show<T>(_ x: T?) -> String { x.map { "\($0)" } ?? "nil" }
    r.record("twoPow53Plus1", show(NSNumber(value: Int64(9_007_199_254_740_993)) as? Double))
    r.record("twoPow53", show(NSNumber(value: Int64(9_007_199_254_740_992)) as? Double))
}
