// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_split_empty_1(_ r: Recorder) {
    let string = "abc"
    let set = CharacterSet()
    r.record("string", string.components(separatedBy: set))
    r.record("reference", (string as NSString).components(separatedBy: set))
}
