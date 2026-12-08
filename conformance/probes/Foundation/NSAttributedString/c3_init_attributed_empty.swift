// SPDX-License-Identifier: Apache-2.0
// C3: init(attributedString:) of an empty attributed string: the length.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_c3_init_attributed_empty(_ r: Recorder) {
    let s = NSAttributedString(attributedString: NSAttributedString(string: ""))
    r.record("length", s.length)
}
