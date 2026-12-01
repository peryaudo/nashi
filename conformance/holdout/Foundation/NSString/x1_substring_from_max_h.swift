// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x1_substring_from_max_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("uvwxyz")
    r.record("value", x.substring(from: NSMaxRange(x.range(of: "vw"))))
}
