// SPDX-License-Identifier: Apache-2.0
// A program's NSUUID subclass converted to UUID.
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

func probe_Foundation_UUID_bridge_subclass(_ r: Recorder) {
    final class Sub: NSUUID {}
    let s = Sub(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")
    r.record("made", s != nil)
    r.record("isSub", s?.isMember(of: Sub.self))
    r.record("bytes", s.map { bytes($0 as UUID) })
}
