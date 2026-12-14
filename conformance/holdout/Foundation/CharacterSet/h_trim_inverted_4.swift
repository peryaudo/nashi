// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_trim_inverted_4(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "cat").inverted
    let string = "zzcat!!"
    r.record("string", string.trimmingCharacters(in: set))
    r.record("reference", (string as NSString).trimmingCharacters(in: set))
}
