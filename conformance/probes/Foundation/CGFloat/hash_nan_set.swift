// SPDX-License-Identifier: Apache-2.0
// NaN in a Set: NaN is not equal to itself.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_nan_set(_ r: Recorder) {
    let s = Set([CGFloat.nan, CGFloat.nan])
    r.record("count", s.count)
    r.record("containsNan", s.contains(.nan))
}
