// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x10_capitalized_of_uppercased_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("mIxEd cAsE")
    r.record("from_upper", ns(s.uppercased).capitalized)
    r.record("direct", s.capitalized)
}
