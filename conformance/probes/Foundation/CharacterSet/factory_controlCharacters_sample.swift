// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_controlCharacters_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.control()
    let points: [UInt32] = [0, 173, 65, 917505]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
