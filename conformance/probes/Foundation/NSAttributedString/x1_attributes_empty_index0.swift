// SPDX-License-Identifier: Apache-2.0
// X1: attributes(at: 0) of an empty attributed string: the count (may end the process).
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_x1_attributes_empty_index0(_ r: Recorder) {
    let s = NSAttributedString(string: "")
    r.record("count", s.attributes(at: 0, effectiveRange: nil).count)
}
