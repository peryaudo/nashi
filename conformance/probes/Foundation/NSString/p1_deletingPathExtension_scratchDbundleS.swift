// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_deletingPathExtension_scratchDbundleS(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("deletingPathExtension", ns("scratch.bundle/").deletingPathExtension)
}
