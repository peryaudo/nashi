// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_punctuationCharacters_bridge(_ r: Recorder) {
    let points = [33, 36, 8212, 65792]
    let reference = NSCharacterSet.punctuationCharacters as NSCharacterSet
    r.record("membership", points.map { reference.longCharacterIsMember(UInt32($0)) })
}
