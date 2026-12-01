// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p5_deletingPathExtension_long_extension(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let t = "a." + String(repeating: "x", count: 300)
    r.record("deletingPathExtension", ns(t).deletingPathExtension)
}
