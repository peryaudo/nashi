// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_mutable_string_3(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "z\u{10400}")
    r.record("membership", "zZ\u{10400}".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
