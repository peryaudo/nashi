// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_split_no_matching_member(_ r: Recorder) {
    let text = "abc"
    let set = CharacterSet(charactersIn: ";")
    r.record("string", text.components(separatedBy: set))
    r.record("reference", (text as NSString).components(separatedBy: set))
}
