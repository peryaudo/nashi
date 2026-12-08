// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_zero_signs_dictionary(_ r: Recorder) {
    let d: [CGFloat: Int] = [0: 1]
    r.record("minusZero", d[CGFloat(-0.0)])
    r.record("sameHash", CGFloat(-0.0).hashValue == CGFloat(0).hashValue)
}
