// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p3_deletingLastPathComponent_StmpS(_ r: Recorder) {
    let text: String = "/tmp/"
    let bridged = text as NSString
    r.record("deletingLastPathComponent", bridged.deletingLastPathComponent)
}
