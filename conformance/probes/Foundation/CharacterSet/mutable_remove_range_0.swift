// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_mutable_remove_range_0(_ r: Recorder) {
    let set = NSMutableCharacterSet(range: NSRange(location: 97, length: 1))
    set.removeCharacters(in: NSRange(location: 97, length: 2))
    let points: [UInt32] = [97-1, 97, 97+1, 97+2]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
