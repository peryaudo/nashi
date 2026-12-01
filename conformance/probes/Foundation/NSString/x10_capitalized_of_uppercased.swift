// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x10_capitalized_of_uppercased(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("hello world")
    r.record("from_upper", ns(s.uppercased).capitalized)
    r.record("direct", s.capitalized)
}
