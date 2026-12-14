// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_insert_string_0(_ r: Recorder) {
    var set = CharacterSet(charactersIn: "ab")
    set.insert(charactersIn: "bc")
    r.record("membership", "abbc!".unicodeScalars.map { set.contains($0) })
}
