// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(string:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_init_string(_ r: Recorder) {
    let f: (String) -> NSAttributedString = NSAttributedString.init(string:)
    _ = f
    r.record("compiled", true)
}
