// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_NSCharacterSet_range_1(_ r: Recorder) {
    let set = NSCharacterSet(range: NSRange(location: 97, length: 0))
    let points: [UInt32] = [97-1, 97, 97+0]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
