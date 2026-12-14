// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_nonBaseCharacters_bridge(_ r: Recorder) {
    let points = [769, 2307, 65, 917760]
    let reference = NSCharacterSet.nonBaseCharacters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
