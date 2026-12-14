// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_letters_sample(_ r: Recorder) {
    let points = [65, 769, 66560, 48]
    r.record("value", points.map { CharacterSet.letters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.letters.contains(Unicode.Scalar($0)!) })
}
