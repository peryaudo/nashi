// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_whitespacesAndNewlines_sample(_ r: Recorder) {
    let points = [9, 13, 65, 8233]
    r.record("value", points.map { CharacterSet.whitespacesAndNewlines.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.whitespacesAndNewlines.contains(Unicode.Scalar($0)!) })
}
