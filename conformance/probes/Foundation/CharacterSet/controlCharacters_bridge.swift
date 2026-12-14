// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_controlCharacters_bridge(_ r: Recorder) {
    let points = [0, 173, 65, 917505]
    let reference = NSCharacterSet.controlCharacters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
