// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_factory_punctuationCharacters_sample(_ r: Recorder) {
    let set = NSMutableCharacterSet.punctuation()
    let points: [UInt32] = [33, 36, 8212, 65792]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
