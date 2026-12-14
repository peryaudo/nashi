// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_mutable_formIntersection_2(_ r: Recorder) {
    let set = NSMutableCharacterSet(charactersIn: "a\u{1F600}")
    set.formIntersection(with: CharacterSet(charactersIn: "\u{1F600}"))
    r.record("membership", "a\u{1F600}\u{1F600}!".unicodeScalars.map { set.longCharacterIsMember($0.value) })
}
