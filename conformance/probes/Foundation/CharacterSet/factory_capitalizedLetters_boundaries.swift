// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_capitalizedLetters_boundaries(_ r: Recorder) {
    let set = NSMutableCharacterSet.capitalizedLetter()
    let points: [UInt32] = [0, 65536, 1114111]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
