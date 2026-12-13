// SPDX-License-Identifier: Apache-2.0
// UUID(uuidString:) and NSUUID(uuidString:) with one text (fullwidth_digits).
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

func probe_Foundation_UUID_parse_fullwidth_digits(_ r: Recorder) {
    let text = "\u{FF11}\u{FF12}\u{FF13}\u{FF14}\u{FF15}\u{FF16}\u{FF17}\u{FF18}-C36C-495A-93FC-0C247A3E6E5F"
    let u = UUID(uuidString: text)
    r.record("uuid", u.map { bytes($0) })
    let o = NSUUID(uuidString: text)
    r.record("nsuuid", o.map { nsBytes($0) })
}
