// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_value_string_3(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "z\u{10400}")
    r.record("membership", "zZ\u{10400}".unicodeScalars.map { set.contains($0) })
}
