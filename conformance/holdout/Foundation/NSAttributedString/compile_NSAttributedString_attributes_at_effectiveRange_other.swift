// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.attributes(at:effectiveRange:), in another form than the public probe compile_NSAttributedString_attributes_at_effectiveRange.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_attributes_at_effectiveRange_other(_ r: Recorder) {
    let s = NSAttributedString(string: "xyz")
    var got = NSRange(location: 0, length: 0)
    let d: [NSAttributedString.Key: Any] = s.attributes(at: 1, effectiveRange: &got)
    let e: [NSAttributedString.Key: Any] = s.attributes(at: 1, effectiveRange: nil)
    _ = (d, e)
    r.record("compiled", true)
}
