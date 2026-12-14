// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_decimalDigits_bridge(_ r: Recorder) {
    let points = [48, 1641, 178, 120792]
    let reference = NSCharacterSet.decimalDigits as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
