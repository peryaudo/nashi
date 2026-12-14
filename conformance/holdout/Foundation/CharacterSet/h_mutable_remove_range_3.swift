// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_mutable_remove_range_3(_ r: Recorder) {
    let set = NSMutableCharacterSet(range: NSRange(location: 120, length: 1))
    set.removeCharacters(in: NSRange(location: 120, length: 3))
    let points: [UInt32] = [120-1, 120, 120+1, 120+3]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
