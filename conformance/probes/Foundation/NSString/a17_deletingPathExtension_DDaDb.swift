// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a17_deletingPathExtension_DDaDb(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("deletingPathExtension", ns("..a.b").deletingPathExtension)
}
