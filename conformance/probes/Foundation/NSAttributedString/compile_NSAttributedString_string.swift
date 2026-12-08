// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.string: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_string(_ r: Recorder) {
    let f: (NSAttributedString) -> String = { $0.string }
    _ = f
    r.record("compiled", true)
}
