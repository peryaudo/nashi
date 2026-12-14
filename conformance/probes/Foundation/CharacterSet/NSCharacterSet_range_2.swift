// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_NSCharacterSet_range_2(_ r: Recorder) {
    let set = NSCharacterSet(range: NSRange(location: 128512, length: 2))
    let points: [UInt32] = [128512-1, 128512, 128512+2]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
