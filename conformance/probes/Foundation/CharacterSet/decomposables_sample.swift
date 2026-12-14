// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_decomposables_sample(_ r: Recorder) {
    let points = [544, 545, 128512, 44032, 64976, 233, 64257]
    r.record("value", points.map { CharacterSet.decomposables.contains(Unicode.Scalar($0)!) })
    r.record("referenceProperty", points.map { NSCharacterSet.decomposables.contains(Unicode.Scalar($0)!) })
}
