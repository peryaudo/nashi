// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_punctuationCharacters_sample(_ r: Recorder) {
    let points = [33, 36, 8212, 65792]
    r.record("value", points.map { CharacterSet.punctuationCharacters.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.punctuationCharacters.contains(Unicode.Scalar($0)!) })
}
