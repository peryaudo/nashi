// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString.setAttributedString(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString_setAttributedString(_ r: Recorder) {
    let f: (NSMutableAttributedString) -> (NSAttributedString) -> Void = NSMutableAttributedString.setAttributedString(_:)
    _ = f
    r.record("compiled", true)
}
