// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_planes_2(_ r: Recorder) {
    let set = CharacterSet().inverted
    let reference = set as NSCharacterSet
    let planes: [UInt8] = [0, 1, 2, 14, 16, 17, 255]
    r.record("value", planes.map { set.hasMember(inPlane: $0) })
    r.record("reference", planes.map { reference.hasMemberInPlane($0) })
}
