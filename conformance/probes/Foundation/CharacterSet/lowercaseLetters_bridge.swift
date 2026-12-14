// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_lowercaseLetters_bridge(_ r: Recorder) {
    let points = [97, 65, 453, 66600]
    let reference = NSCharacterSet.lowercaseLetters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
