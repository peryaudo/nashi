// SPDX-License-Identifier: Apache-2.0
// debugDescription of a fixed NSUUID, address masked.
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

func probe_Foundation_UUID_ns_debug_description(_ r: Recorder) {
    let o = seq as NSUUID
    let text = o.debugDescription.replacingOccurrences(of: "0x[0-9a-f]+", with: "0x?", options: .regularExpression)
    r.record("debugDescription", text)
    r.record("containsUUIDString", o.debugDescription.contains(seq.uuidString))
}
