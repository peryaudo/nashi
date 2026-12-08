// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(attributedString:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_init_attributedString(_ r: Recorder) {
    let f: (NSAttributedString) -> NSAttributedString = NSAttributedString.init(attributedString:)
    _ = f
    r.record("compiled", true)
}
