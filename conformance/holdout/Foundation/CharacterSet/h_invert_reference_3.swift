// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_invert_reference_3(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "\u{10400}")
    let inverse = (set as NSCharacterSet).inverted
    let roundTrip = inverse.inverted
    r.record("inverse", "a!\u{1F600}\u{10400}".unicodeScalars.map { inverse.contains($0) })
    r.record("doubleInversion", roundTrip == set)
}
