// SPDX-License-Identifier: Apache-2.0
// S2: length of "abc" after appending "de".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_s2_length_after_append(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    m.append(NSAttributedString(string: "de"))
    r.record("length", m.length)
}
