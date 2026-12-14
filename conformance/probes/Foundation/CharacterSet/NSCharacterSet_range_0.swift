// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_NSCharacterSet_range_0(_ r: Recorder) {
    let set = NSCharacterSet(range: NSRange(location: 97, length: 3))
    let points: [UInt32] = [97-1, 97, 97+3]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
