// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_illegalCharacters_sample(_ r: Recorder) {
    let points = [544, 545, 128512, 44032, 64976, 1114111]
    r.record("value", points.map { CharacterSet.illegalCharacters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.illegalCharacters.contains(Unicode.Scalar($0)!) })
}
