// SPDX-License-Identifier: Apache-2.0
// uuidString letters for bytes 0xAB 0xCD 0xEF.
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

func probe_Foundation_UUID_string_a_to_f_case(_ r: Recorder) {
    r.record("s", UUID(uuid: (0xAB,0xCD,0xEF,0xab,0xcd,0xef,0,0,0,0,0,0,0,0,0,0)).uuidString)
}
