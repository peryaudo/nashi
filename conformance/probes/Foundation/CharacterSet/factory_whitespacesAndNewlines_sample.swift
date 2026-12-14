// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_whitespacesAndNewlines_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.whitespaceAndNewline()
    let points: [UInt32] = [9, 13, 65, 8233]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
