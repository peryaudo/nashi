// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_controlCharacters_sample(_ r: Recorder) {
    let points = [0, 173, 65, 917505]
    r.record("value", points.map { CharacterSet.controlCharacters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.controlCharacters.contains(Unicode.Scalar($0)!) })
}
