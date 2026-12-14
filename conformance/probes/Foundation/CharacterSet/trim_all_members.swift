// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_trim_all_members(_ r: Recorder) {
    let text = "abba"
    let set = CharacterSet(charactersIn: "ab")
    r.record("string", text.trimmingCharacters(in: set))
    r.record("reference", (text as NSString).trimmingCharacters(in: set))
}
