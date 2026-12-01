// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p9_deletingLastPathComponent_h_tilde_x(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("deletingLastPathComponent", ns("~/x").deletingLastPathComponent)
}
