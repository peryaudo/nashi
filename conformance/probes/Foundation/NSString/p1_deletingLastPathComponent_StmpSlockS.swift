// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_deletingLastPathComponent_StmpSlockS(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("deletingLastPathComponent", ns("/tmp/lock/").deletingLastPathComponent)
}
