// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_factory_whitespacesAndNewlines_other_points(_ r: Recorder) {
    let set = NSMutableCharacterSet.whitespaceAndNewline()
    let points: [UInt32] = [9, 65, 8233, 66560]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
