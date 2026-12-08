// SPDX-License-Identifier: Apache-2.0
// U1: length of "a\u{1F600}b" (4 UTF-16 units, 3 characters or scalars, 6 UTF-8 bytes).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u1_length_surrogate_pair(_ r: Recorder) {
    r.record("length", NSAttributedString(string: "a\u{1F600}b").length)
}
