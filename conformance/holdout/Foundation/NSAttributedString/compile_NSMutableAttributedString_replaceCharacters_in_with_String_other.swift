// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.replaceCharacters(in:with:) taking a String, in another form than the public probe compile_NSMutableAttributedString_replaceCharacters_in_with_String.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_replaceCharacters_in_with_String_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "xyz")
    m.replaceCharacters(in: NSRange(location: 0, length: 1), with: "w")
    r.record("compiled", true)
}
