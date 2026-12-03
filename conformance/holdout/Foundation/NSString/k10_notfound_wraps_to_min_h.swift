// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k10_notfound_wraps_to_min_h(_ r: Recorder) {
    r.record("wraps", NSNotFound &+ 1 == Int.min)
    r.record("is_max", UInt(bitPattern: NSNotFound) == UInt(Int.max))
}
