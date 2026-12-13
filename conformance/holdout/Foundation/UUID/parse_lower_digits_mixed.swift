// SPDX-License-Identifier: Apache-2.0
// UUID(uuidString:) and NSUUID(uuidString:) with one text (lower_digits_mixed).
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

func probe_Foundation_UUID_parse_lower_digits_mixed(_ r: Recorder) {
    let text = "0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d"
    let u = UUID(uuidString: text)
    r.record("uuid", u.map { bytes($0) })
    let o = NSUUID(uuidString: text)
    r.record("nsuuid", o.map { nsBytes($0) })
}
