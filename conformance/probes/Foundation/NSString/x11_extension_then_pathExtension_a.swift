// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x11_extension_then_pathExtension_a(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let e = ns("a").appendingPathExtension("txt") ?? "<nil>"
    r.record("pathExtension", ns(e).pathExtension)
}
