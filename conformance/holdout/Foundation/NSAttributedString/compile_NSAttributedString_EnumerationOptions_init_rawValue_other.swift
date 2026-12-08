// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions.init(rawValue:), in another form than the public probe compile_NSAttributedString_EnumerationOptions_init_rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_init_rawValue_other(_ r: Recorder) {
    let o = NSAttributedString.EnumerationOptions(rawValue: 0)
    let u: UInt = o.rawValue
    _ = u
    r.record("compiled", true)
}
