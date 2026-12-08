// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(string:attributes:), in another form than the public probe compile_NSAttributedString_init_string_attributes.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_init_string_attributes_other(_ r: Recorder) {
    let s = NSAttributedString(string: "xyz", attributes: [NSAttributedString.Key("q"): NSNumber(value: 4)])
    _ = s
    r.record("compiled", true)
}
