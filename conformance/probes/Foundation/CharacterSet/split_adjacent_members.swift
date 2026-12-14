// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_split_adjacent_members(_ r: Recorder) {
    let text = ",a;;b,"
    let set = CharacterSet(charactersIn: ",;")
    r.record("string", text.components(separatedBy: set))
    r.record("reference", (text as NSString).components(separatedBy: set))
}
