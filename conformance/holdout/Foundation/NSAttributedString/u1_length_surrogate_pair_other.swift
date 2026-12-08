// SPDX-License-Identifier: Apache-2.0
// U1: the behavior of the public probe u1_length_surrogate_pair, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u1_length_surrogate_pair_other(_ r: Recorder) {
    r.record("length", NSAttributedString(string: "\u{1F680}xy\u{1F600}").length)
}
