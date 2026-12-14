// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_invert_mutating_2(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "\u{1F600}").inverted
    var inverse = set
    inverse.invert()
    var roundTrip = inverse
    roundTrip.invert()
    r.record("inverse", "a!\u{1F600}\u{10400}".unicodeScalars.map { inverse.contains($0) })
    r.record("doubleInversion", roundTrip == set)
}
