// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_urlQueryAllowed_sample(_ r: Recorder) {
    let points = [32, 35, 37, 47, 58, 63, 64, 91, 93, 65, 233]
    r.record("value", points.map { CharacterSet.urlQueryAllowed.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.urlQueryAllowed.contains(Unicode.Scalar($0)!) })
}
