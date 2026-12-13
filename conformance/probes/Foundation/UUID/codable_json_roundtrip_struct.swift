// SPDX-License-Identifier: Apache-2.0
// JSON round trip of a struct holding a UUID.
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

func probe_Foundation_UUID_codable_json_roundtrip_struct(_ r: Recorder) {
    struct Holder: Codable, Equatable { var id: UUID }
    let h = Holder(id: example)
    let back = try? JSONDecoder().decode(Holder.self, from: JSONEncoder().encode(h))
    r.record("equal", back == h)
}
