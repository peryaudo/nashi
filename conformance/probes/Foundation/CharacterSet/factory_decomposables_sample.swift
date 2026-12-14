// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_decomposables_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.decomposable()
    let points: [UInt32] = [544, 545, 128512, 44032, 64976, 233, 64257]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
