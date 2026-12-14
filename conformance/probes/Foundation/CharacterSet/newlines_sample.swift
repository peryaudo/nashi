// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_newlines_sample(_ r: Recorder) {
    let points = [10, 13, 32, 8232]
    r.record("value", points.map { CharacterSet.newlines.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.newlines.contains(Unicode.Scalar($0)!) })
}
