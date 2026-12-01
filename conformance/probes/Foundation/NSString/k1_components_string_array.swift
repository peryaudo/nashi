// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_components_string_array(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: [String] = ns("a,b").components(separatedBy: ",")
    r.record("components", v)
}
