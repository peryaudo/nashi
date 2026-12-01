// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x4_components_then_path(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let parts = ns("/usr/local/bin").components(separatedBy: "/")
    r.record("parts", parts)
    r.record("path", NSString.path(withComponents: parts))
}
