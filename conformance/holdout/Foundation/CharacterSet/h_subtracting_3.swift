// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_subtracting_3(_ r: Recorder) {
    let left: CharacterSet = CharacterSet(charactersIn: "xy").inverted
    let result = left.subtracting(CharacterSet(charactersIn: "yz"))
    r.record("membership", "xyz!".unicodeScalars.map { result.contains($0) })
}
