// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_trim_preserves_interior(_ r: Recorder) {
    let text = "##x?y#"
    let set = CharacterSet(charactersIn: "#?")
    r.record("string", text.trimmingCharacters(in: set))
    r.record("reference", (text as NSString).trimmingCharacters(in: set))
}
