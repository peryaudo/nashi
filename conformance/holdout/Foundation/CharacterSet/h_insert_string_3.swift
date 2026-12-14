// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_insert_string_3(_ r: Recorder) {
    var set = CharacterSet(charactersIn: "xy")
    set.insert(charactersIn: "yz")
    r.record("membership", "xyyz!".unicodeScalars.map { set.contains($0) })
}
