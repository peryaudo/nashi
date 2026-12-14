// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_capitalizedLetters_sample(_ r: Recorder) {
    let points = [65, 452, 453, 454]
    r.record("value", points.map { CharacterSet.capitalizedLetters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.capitalizedLetters.contains(Unicode.Scalar($0)!) })
}
