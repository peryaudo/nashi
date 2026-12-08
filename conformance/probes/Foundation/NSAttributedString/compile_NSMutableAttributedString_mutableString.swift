// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.mutableString: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_mutableString(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> NSMutableString = { $0.mutableString }
    _ = f
    r.record("compiled", true)
}
