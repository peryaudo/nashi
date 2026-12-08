// SPDX-License-Identifier: Apache-2.0
// S2: the behavior of the public probe s2_length_ascii, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_s2_length_ascii_other(_ r: Recorder) {
    r.record("length", NSAttributedString(string: "0123456789").length)
}
