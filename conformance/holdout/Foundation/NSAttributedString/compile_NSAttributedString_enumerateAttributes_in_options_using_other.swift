// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.enumerateAttributes(in:options:using:), in another form than the public probe compile_NSAttributedString_enumerateAttributes_in_options_using.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_enumerateAttributes_in_options_using_other(_ r: Recorder) {
    let s = NSAttributedString(string: "xyz")
    s.enumerateAttributes(in: NSRange(location: 0, length: 3), options: [.reverse]) { (d: [NSAttributedString.Key: Any], range: NSRange, stop: UnsafeMutablePointer<ObjCBool>) in _ = (d, range); stop.pointee = true }
    r.record("compiled", true)
}
