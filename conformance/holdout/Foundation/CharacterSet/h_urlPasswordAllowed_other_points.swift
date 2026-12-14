// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_urlPasswordAllowed_other_points(_ r: Recorder) {
    let points = [33, 38, 43, 59, 61, 123, 0x1F642]
    r.record("value", points.map { CharacterSet.urlPasswordAllowed.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.urlPasswordAllowed.contains(Unicode.Scalar($0)!) })
}
