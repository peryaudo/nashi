// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_uppercaseLetters_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.uppercaseLetter()
    let points: [UInt32] = [65, 97, 453, 66560]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
