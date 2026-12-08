// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.beginEditing(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_beginEditing(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> () -> Void = NSMutableAttributedString.beginEditing
    _ = f
    r.record("compiled", true)
}
