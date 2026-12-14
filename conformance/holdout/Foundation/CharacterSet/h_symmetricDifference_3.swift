// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_symmetricDifference_3(_ r: Recorder) {
    let left: CharacterSet = CharacterSet(charactersIn: "xy").inverted
    let result = left.symmetricDifference(CharacterSet(charactersIn: "yz"))
    r.record("membership", "xyz!".unicodeScalars.map { result.contains($0) })
}
