// SPDX-License-Identifier: Apache-2.0
// A program's NSUUID subclass built through the inherited init(), then converted to UUID.
import Foundation
import ProbeKit

private final class Sub: NSUUID {}

func probe_Foundation_UUID_bridge_subclass_init_bytes(_ r: Recorder) {
    let s = Sub()
    r.record("isSub", s.isMember(of: Sub.self))
    r.record("count", withUnsafeBytes(of: (s as UUID).uuid) { $0.count })
}
