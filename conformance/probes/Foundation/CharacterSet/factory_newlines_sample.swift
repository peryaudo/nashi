// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_newlines_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.newline()
    let points: [UInt32] = [10, 13, 32, 8232]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
