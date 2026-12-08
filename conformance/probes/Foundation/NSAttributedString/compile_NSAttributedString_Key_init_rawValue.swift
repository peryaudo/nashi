// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.Key.init(rawValue:), not failable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_Key_init_rawValue(_ r: Recorder) {
    let f: (String) -> NSAttributedString.Key = NSAttributedString.Key.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
