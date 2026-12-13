// SPDX-License-Identifier: Apache-2.0
// Twenty UUID() values all version 4, variant 10, distinct.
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

func probe_Foundation_UUID_random_uuid_many_version_variant(_ r: Recorder) {
    var all = [UUID]()
    for _ in 0..<20 { all.append(UUID()) }
    r.record("allVersion4", all.allSatisfy { ($0.uuid.6 >> 4) == 4 })
    r.record("allVariant", all.allSatisfy { ($0.uuid.8 >> 6) == 2 })
    r.record("distinct", Set(all).count)
}
