// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_nonBaseCharacters_sample(_ r: Recorder) {
    let points = [769, 2307, 65, 917760]
    r.record("value", points.map { CharacterSet.nonBaseCharacters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.nonBaseCharacters.contains(Unicode.Scalar($0)!) })
}
