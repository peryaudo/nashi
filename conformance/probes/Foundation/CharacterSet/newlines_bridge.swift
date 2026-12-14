// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_newlines_bridge(_ r: Recorder) {
    let points = [10, 13, 32, 8232]
    let reference = NSCharacterSet.newlines as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
