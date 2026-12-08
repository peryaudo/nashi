// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.addAttribute(_:value:range:), in another form than the public probe compile_NSMutableAttributedString_addAttribute_value_range.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_addAttribute_value_range_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "xyz")
    m.addAttribute(NSAttributedString.Key("q"), value: NSNumber(value: 4), range: NSRange(location: 0, length: 2))
    r.record("compiled", true)
}
