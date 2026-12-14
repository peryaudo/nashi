// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_illegalCharacters_bridge(_ r: Recorder) {
    let points = [544, 545, 128512, 44032, 64976, 1114111]
    let reference = NSCharacterSet.illegalCharacters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
