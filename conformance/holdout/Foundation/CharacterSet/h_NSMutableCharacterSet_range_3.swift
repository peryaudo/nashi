// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_NSMutableCharacterSet_range_3(_ r: Recorder) {
    let set = NSMutableCharacterSet(range: NSRange(location: 120, length: 2))
    let points: [UInt32] = [120-1, 120, 120+2]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
