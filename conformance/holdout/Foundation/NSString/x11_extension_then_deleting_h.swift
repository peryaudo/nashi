// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x11_extension_then_deleting_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let e = ns("/var/q.r").appendingPathExtension("txt") ?? "<nil>"
    r.record("deletingPathExtension", ns(e).deletingPathExtension)
}
