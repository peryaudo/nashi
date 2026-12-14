// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_percent_encode_selective_members(_ r: Recorder) {
    let text = "a+b é"
    let set = CharacterSet(charactersIn: "a+b")
    r.record("string", text.addingPercentEncoding(withAllowedCharacters: set))
    r.record("reference", (text as NSString).addingPercentEncoding(withAllowedCharacters: set))
}
