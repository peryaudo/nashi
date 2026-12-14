// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_urlPathAllowed_sample(_ r: Recorder) {
    let points = [32, 35, 37, 47, 58, 63, 64, 91, 93, 65, 233]
    r.record("value", points.map { CharacterSet.urlPathAllowed.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.urlPathAllowed.contains(Unicode.Scalar($0)!) })
}
