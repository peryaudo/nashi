// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_split_empty_4(_ r: Recorder) {
    let string = "zzcat!!"
    let set = CharacterSet()
    r.record("string", string.components(separatedBy: set))
    r.record("reference", (string as NSString).components(separatedBy: set))
}
