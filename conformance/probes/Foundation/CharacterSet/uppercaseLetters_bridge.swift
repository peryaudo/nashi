// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_uppercaseLetters_bridge(_ r: Recorder) {
    let points = [65, 97, 453, 66560]
    let reference = NSCharacterSet.uppercaseLetters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
