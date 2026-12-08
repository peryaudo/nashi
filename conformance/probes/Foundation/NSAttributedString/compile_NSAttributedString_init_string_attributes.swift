// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(string:attributes:) and its default nil: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_init_string_attributes(_ r: Recorder) {
    let f: (String, [NSAttributedString.Key: Any]?) -> NSAttributedString = NSAttributedString.init(string:attributes:)
    let g: () -> NSAttributedString = { NSAttributedString(string: "a", attributes: nil) }
    _ = (f, g)
    r.record("compiled", true)
}
