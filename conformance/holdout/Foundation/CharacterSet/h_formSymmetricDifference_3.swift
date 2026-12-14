// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_formSymmetricDifference_3(_ r: Recorder) {
    var result: CharacterSet = CharacterSet(charactersIn: "xy").inverted
    result.formSymmetricDifference(CharacterSet(charactersIn: "yz"))
    r.record("membership", "xyz!".unicodeScalars.map { result.contains($0) })
}
