// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_decimalDigits_boundaries(_ r: Recorder) {
    let points = [0, 127, 128, 65535, 65536, 1114111]
    r.record("value", points.map { CharacterSet.decimalDigits.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.decimalDigits.contains(Unicode.Scalar($0)!) })
}
