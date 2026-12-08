// SPDX-License-Identifier: Apache-2.0
// K1: the behavior of the public probe k1_init_raw_value, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_k1_init_raw_value_other(_ r: Recorder) {
    r.record("raw", NSAttributedString.Key("q.r-s").rawValue)
}
