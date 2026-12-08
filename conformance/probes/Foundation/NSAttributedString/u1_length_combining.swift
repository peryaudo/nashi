// SPDX-License-Identifier: Apache-2.0
// U1: length of "e\u{0301}" (1 character, 2 scalars or UTF-16 units).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u1_length_combining(_ r: Recorder) {
    r.record("length", NSAttributedString(string: "e\u{0301}").length)
}
