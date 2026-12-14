// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_lowercaseLetters_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.lowercaseLetter()
    let points: [UInt32] = [97, 65, 453, 66600]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
