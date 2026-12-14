// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_capitalizedLetters_boundaries(_ r: Recorder) {
    let points = [0, 127, 128, 65535, 65536, 1114111]
    r.record("value", points.map { CharacterSet.capitalizedLetters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.capitalizedLetters.contains(Unicode.Scalar($0)!) })
}
