// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_domain_whitespacesAndNewlines(_ r: Recorder) {
    let set = CharacterSet.whitespacesAndNewlines
    let reference = set as NSCharacterSet
    var ranges: [[Int]] = []
    var start: Int?
    for point in 0...0x10FFFF {
        let member: Bool
        if let scalar = Unicode.Scalar(point) {
            member = set.contains(scalar)
        } else {
            member = reference.longCharacterIsMember(UInt32(point))
        }
        if member {
            if start == nil { start = point }
        } else if let lower = start {
            ranges.append([lower, point - 1])
            start = nil
        }
    }
    if let lower = start { ranges.append([lower, 0x10FFFF]) }
    r.record("ranges", ranges)
}
