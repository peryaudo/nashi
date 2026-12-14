// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_value_string_1(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "")
    r.record("membership", "abc".unicodeScalars.map { set.contains($0) })
}
