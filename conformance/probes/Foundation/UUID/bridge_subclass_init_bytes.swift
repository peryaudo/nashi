// SPDX-License-Identifier: Apache-2.0
// A program's NSUUID subclass built through the inherited init(uuidBytes:), then converted to UUID.
import Foundation
import ProbeKit

private final class Sub: NSUUID {}

func probe_Foundation_UUID_bridge_subclass_init_bytes(_ r: Recorder) {
    let b: [UInt8] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]
    let s = Sub(uuidBytes: b)
    r.record("isSub", s.isMember(of: Sub.self))
    r.record("bytes", withUnsafeBytes(of: (s as UUID).uuid) { $0.map { Int($0) } })
}
