// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_whitespaces_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.whitespace()
    let points: [UInt32] = [9, 10, 32, 160]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
