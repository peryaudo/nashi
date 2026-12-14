// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_decimalDigits_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.decimalDigit()
    let points: [UInt32] = [48, 1641, 178, 120792]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
