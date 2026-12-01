// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_round_trip_absolute_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let parts: [String] = ["/", "usr", "bin"]
    let p = NSString.path(withComponents: parts)
    r.record("components", ns(p).pathComponents)
    r.record("equal", ns(p).pathComponents == parts)
}
