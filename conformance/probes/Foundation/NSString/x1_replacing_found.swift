// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x1_replacing_found(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("abcd")
    r.record("value", x.replacingCharacters(in: x.range(of: "bc"), with: "X"))
}
