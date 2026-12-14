// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_remove_string_3(_ r: Recorder) {
    var set = CharacterSet(charactersIn: "xy")
    set.remove(charactersIn: "yz")
    r.record("membership", "xyyz!".unicodeScalars.map { set.contains($0) })
}
