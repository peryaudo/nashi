// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_insert_string_1(_ r: Recorder) {
    var set = CharacterSet(charactersIn: "")
    set.insert(charactersIn: "")
    r.record("membership", "!".unicodeScalars.map { set.contains($0) })
}
