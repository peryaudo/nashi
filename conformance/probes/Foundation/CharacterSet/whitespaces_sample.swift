// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_whitespaces_sample(_ r: Recorder) {
    let points = [9, 10, 32, 160]
    r.record("value", points.map { CharacterSet.whitespaces.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.whitespaces.contains(Unicode.Scalar($0)!) })
}
