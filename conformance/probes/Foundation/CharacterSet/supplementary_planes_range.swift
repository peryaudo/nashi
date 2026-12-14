// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_supplementary_planes_range(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "\u{10400}"..."\u{10402}")
    let reference = set as NSCharacterSet
    let planes: [UInt8] = Array(0...16)
    r.record("valuePlanes", planes.map { set.hasMember(inPlane: $0) })
    r.record("referencePlanes", planes.map { reference.hasMemberInPlane($0) })
}
