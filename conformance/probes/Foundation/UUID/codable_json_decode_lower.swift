// SPDX-License-Identifier: Apache-2.0
// JSONDecoder of a lower-case UUID string.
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

func probe_Foundation_UUID_codable_json_decode_lower(_ r: Recorder) {
    let d = try? JSONDecoder().decode([UUID].self, from: Data("[\"e621e1f8-c36c-495a-93fc-0c247a3e6e5f\"]".utf8))
    r.record("bytes", d.map { $0.map { bytes($0) } })
}
