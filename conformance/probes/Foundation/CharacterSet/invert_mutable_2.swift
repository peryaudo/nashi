// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_invert_mutable_2(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "\u{1F600}").inverted
    let reference = (set as NSCharacterSet).mutableCopy() as! NSMutableCharacterSet
    reference.invert()
    let inverse = reference as CharacterSet
    reference.invert()
    let roundTrip = reference as CharacterSet
    r.record("inverse", "a!\u{1F600}\u{10400}".unicodeScalars.map { inverse.contains($0) })
    r.record("doubleInversion", roundTrip == set)
}
