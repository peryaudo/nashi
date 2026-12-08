// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.Key.init(rawValue:), in another form than the public probe compile_NSAttributedString_Key_init_rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_Key_init_rawValue_other(_ r: Recorder) {
    let k: NSAttributedString.Key = NSAttributedString.Key(rawValue: "q")
    let s: String = k.rawValue
    _ = s
    r.record("compiled", true)
}
