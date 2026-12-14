// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_alphanumerics_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.alphanumeric()
    let points: [UInt32] = [48, 65, 769, 8544]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
