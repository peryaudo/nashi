// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_percent_encode_existing_escape(_ r: Recorder) {
    let text = "a%20"
    let set = CharacterSet(charactersIn: "a0123456789")
    r.record("string", text.addingPercentEncoding(withAllowedCharacters: set))
    r.record("reference", (text as NSString).addingPercentEncoding(withAllowedCharacters: set))
}
