// SPDX-License-Identifier: Apache-2.0
// U2: isEqual(to:) between init(string:attributes: nil), init(string:attributes: [:]) and init(string:), each of "ab".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u2_nil_empty_plain(_ r: Recorder) {
    let a = NSAttributedString(string: "ab", attributes: nil)
    let b = NSAttributedString(string: "ab", attributes: [:])
    let c = NSAttributedString(string: "ab")
    r.record("nil_empty", a.isEqual(to: b))
    r.record("nil_plain", a.isEqual(to: c))
    r.record("empty_plain", b.isEqual(to: c))
}
