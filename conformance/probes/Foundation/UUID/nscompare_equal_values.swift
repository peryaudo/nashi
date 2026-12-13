// SPDX-License-Identifier: Apache-2.0
// NSUUID.compare(_:) for a pair (equal_values).
import Foundation
import ProbeKit

private func bytes(_ u: UUID) -> [Int] { withUnsafeBytes(of: u.uuid) { $0.map { Int($0) } } }
private func nsBytes(_ o: NSUUID) -> [Int] {
    var b = [UInt8](repeating: 0, count: 16)
    b.withUnsafeMutableBufferPointer { o.getBytes($0.baseAddress!) }
    return b.map { Int($0) }
}
private let seq = UUID(uuid: (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15))
private let example = UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!

func probe_Foundation_UUID_nscompare_equal_values(_ r: Recorder) {
    let a = UUID(uuid: (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15))
    let b = UUID(uuid: (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15))
    r.record("aToB", (a as NSUUID).compare(b).rawValue)
    r.record("bToA", (b as NSUUID).compare(a).rawValue)
}
