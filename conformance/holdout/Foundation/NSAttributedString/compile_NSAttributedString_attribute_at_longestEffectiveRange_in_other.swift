// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.attribute(_:at:longestEffectiveRange:in:), in another form than the public probe compile_NSAttributedString_attribute_at_longestEffectiveRange_in.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_attribute_at_longestEffectiveRange_in_other(_ r: Recorder) {
    let s = NSAttributedString(string: "xyz")
    var got = NSRange(location: 0, length: 0)
    let v: Any? = s.attribute(NSAttributedString.Key("q"), at: 0, longestEffectiveRange: &got, in: NSRange(location: 0, length: 3))
    _ = v
    r.record("compiled", true)
}
