// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether 0 and -0, which are equal, hash alike.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_zero_signs(_ r: Recorder) {
    r.record("sameHash", CGFloat(0).hashValue == CGFloat(-0.0).hashValue)
    r.record("setCount", Set([CGFloat(0), CGFloat(-0.0)]).count)
}
