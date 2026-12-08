// SPDX-License-Identifier: Apache-2.0
// U2: the count of attributes(at: 0) for init(string:attributes: nil) and init(string:attributes: [:]) of "ab".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u2_nil_empty_counts(_ r: Recorder) {
    let a = NSAttributedString(string: "ab", attributes: nil)
    let b = NSAttributedString(string: "ab", attributes: [:])
    r.record("nil", a.attributes(at: 0, effectiveRange: nil).count)
    r.record("empty", b.attributes(at: 0, effectiveRange: nil).count)
}
