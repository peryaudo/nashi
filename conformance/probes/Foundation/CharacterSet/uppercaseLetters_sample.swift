// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_uppercaseLetters_sample(_ r: Recorder) {
    let points = [65, 97, 453, 66560]
    r.record("value", points.map { CharacterSet.uppercaseLetters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.uppercaseLetters.contains(Unicode.Scalar($0)!) })
}
