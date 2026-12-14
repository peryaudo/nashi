// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_capitalizedLetters_bridge(_ r: Recorder) {
    let points = [65, 452, 453, 454]
    let reference = NSCharacterSet.capitalizedLetters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
