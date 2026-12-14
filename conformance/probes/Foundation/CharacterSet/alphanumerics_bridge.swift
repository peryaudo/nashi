// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_alphanumerics_bridge(_ r: Recorder) {
    let points = [48, 65, 769, 8544]
    let reference = NSCharacterSet.alphanumerics as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
