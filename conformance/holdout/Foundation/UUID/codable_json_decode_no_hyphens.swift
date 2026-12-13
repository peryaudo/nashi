// SPDX-License-Identifier: Apache-2.0
// JSONDecoder of a UUID string without hyphens.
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

func probe_Foundation_UUID_codable_json_decode_no_hyphens(_ r: Recorder) {
    let d = try? JSONDecoder().decode([UUID].self, from: Data("[\"000102030405060708090A0B0C0D0E0F\"]".utf8))
    r.record("bytes", d.map { $0.map { bytes($0) } })
}
