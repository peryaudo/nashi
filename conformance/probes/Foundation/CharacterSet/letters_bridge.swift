// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_letters_bridge(_ r: Recorder) {
    let points = [65, 769, 66560, 48]
    let reference = NSCharacterSet.letters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
