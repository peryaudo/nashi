// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_letters_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.letter()
    let points: [UInt32] = [65, 769, 66560, 48]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
