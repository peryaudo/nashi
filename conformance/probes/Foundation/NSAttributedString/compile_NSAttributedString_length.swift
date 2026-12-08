// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.length: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_length(_ r: Recorder) {
    let f: (NSAttributedString) -> Int = { $0.length }
    _ = f
    r.record("compiled", true)
}
