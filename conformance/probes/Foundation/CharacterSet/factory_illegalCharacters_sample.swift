// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_illegalCharacters_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.illegal()
    let points: [UInt32] = [544, 545, 128512, 44032, 64976, 1114111]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
