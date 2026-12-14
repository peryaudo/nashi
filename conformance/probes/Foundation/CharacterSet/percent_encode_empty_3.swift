// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_percent_encode_empty_3(_ r: Recorder) {
    let string = "aé"
    let set = CharacterSet()
    r.record("string", string.addingPercentEncoding(withAllowedCharacters: set))
    r.record("reference", (string as NSString).addingPercentEncoding(withAllowedCharacters: set))
}
