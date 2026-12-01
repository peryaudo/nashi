// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x1_search_result_as_argument_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("one two three")
    let found = s.range(of: "two")
    r.record("substring", s.substring(with: found))
    r.record("replacing", s.replacingCharacters(in: found, with: "X"))
    r.record("after", s.substring(from: NSMaxRange(found)))
}
