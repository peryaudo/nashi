// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_decimalDigits_sample(_ r: Recorder) {
    let points = [48, 1641, 178, 120792]
    r.record("value", points.map { CharacterSet.decimalDigits.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.decimalDigits.contains(Unicode.Scalar($0)!) })
}
