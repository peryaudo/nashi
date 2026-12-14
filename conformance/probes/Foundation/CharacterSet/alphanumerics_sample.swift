// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_alphanumerics_sample(_ r: Recorder) {
    let points = [48, 65, 769, 8544]
    r.record("value", points.map { CharacterSet.alphanumerics.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.alphanumerics.contains(Unicode.Scalar($0)!) })
}
