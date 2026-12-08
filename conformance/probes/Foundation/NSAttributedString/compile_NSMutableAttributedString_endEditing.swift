// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.endEditing(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_endEditing(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> () -> Void = NSMutableAttributedString.endEditing
    _ = f
    r.record("compiled", true)
}
