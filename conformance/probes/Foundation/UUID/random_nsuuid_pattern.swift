// SPDX-License-Identifier: Apache-2.0
// Shape of NSUUID().uuidString.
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

func probe_Foundation_UUID_random_nsuuid_pattern(_ r: Recorder) {
    let s = NSUUID().uuidString
    let allowed = Set("0123456789ABCDEF-")
    r.record("length", s.count)
    r.record("groups", s.split(separator: "-", omittingEmptySubsequences: false).map { $0.count })
    r.record("allowedCharacters", s.allSatisfy { allowed.contains($0) })
}
