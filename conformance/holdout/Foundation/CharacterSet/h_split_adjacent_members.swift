// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_split_adjacent_members(_ r: Recorder) {
    let text = ":x||y:"
    let set = CharacterSet(charactersIn: ":|")
    r.record("string", text.components(separatedBy: set))
    r.record("reference", (text as NSString).components(separatedBy: set))
}
