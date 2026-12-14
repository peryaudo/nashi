// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_whitespaces_bridge(_ r: Recorder) {
    let points = [9, 10, 32, 160]
    let reference = NSCharacterSet.whitespaces as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
