// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a17_deletingPathExtension_dot_long(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("deletingPathExtension", ns("." + String(repeating: "a", count: 300)).deletingPathExtension)
}
