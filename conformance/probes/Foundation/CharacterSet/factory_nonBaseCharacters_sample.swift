// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_nonBaseCharacters_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.nonBase()
    let points: [UInt32] = [769, 2307, 65, 917760]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
