// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_whitespacesAndNewlines_bridge(_ r: Recorder) {
    let points = [9, 13, 65, 8233]
    let reference = NSCharacterSet.whitespacesAndNewlines as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
