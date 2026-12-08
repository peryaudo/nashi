// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.setAttributes(_:range:), in another form than the public probe compile_NSMutableAttributedString_setAttributes_range.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_setAttributes_range_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "xyz")
    m.setAttributes(nil, range: NSRange(location: 0, length: 1))
    m.setAttributes([NSAttributedString.Key("q"): NSNumber(value: 4)], range: NSRange(location: 1, length: 1))
    r.record("compiled", true)
}
