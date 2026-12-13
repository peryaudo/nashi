// SPDX-License-Identifier: Apache-2.0
// AnyHashable of an NSUUID against that of a UUID.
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

func probe_Foundation_UUID_bridge_anyhashable_equal(_ r: Recorder) {
    let o = seq as NSUUID
    r.record("equal", AnyHashable(o) == AnyHashable(seq))
    r.record("hashEqual", AnyHashable(o).hashValue == AnyHashable(seq).hashValue)
}
