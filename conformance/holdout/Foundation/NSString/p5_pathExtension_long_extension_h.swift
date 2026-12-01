// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p5_pathExtension_long_extension_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let t = "b." + String(repeating: "y", count: 250)
    r.record("pathExtension", ns(t).pathExtension)
}
