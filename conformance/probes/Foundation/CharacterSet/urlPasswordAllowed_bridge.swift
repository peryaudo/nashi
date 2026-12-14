// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_urlPasswordAllowed_bridge(_ r: Recorder) {
    let points = [32, 35, 37, 47, 58, 63, 64, 91, 93, 65, 233]
    let reference = NSCharacterSet.urlPasswordAllowed as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
