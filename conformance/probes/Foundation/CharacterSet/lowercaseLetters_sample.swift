// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_lowercaseLetters_sample(_ r: Recorder) {
    let points = [97, 65, 453, 66600]
    r.record("value", points.map { CharacterSet.lowercaseLetters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.lowercaseLetters.contains(Unicode.Scalar($0)!) })
}
