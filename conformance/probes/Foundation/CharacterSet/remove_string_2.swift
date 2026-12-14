// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_remove_string_2(_ r: Recorder) {
    var set = CharacterSet(charactersIn: "a\u{1F600}")
    set.remove(charactersIn: "\u{1F600}")
    r.record("membership", "a\u{1F600}\u{1F600}!".unicodeScalars.map { set.contains($0) })
}
