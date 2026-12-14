// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_percent_encode_empty_4(_ r: Recorder) {
    let string = "zø"
    let set = CharacterSet()
    r.record("string", string.addingPercentEncoding(withAllowedCharacters: set))
    r.record("reference", (string as NSString).addingPercentEncoding(withAllowedCharacters: set))
}
