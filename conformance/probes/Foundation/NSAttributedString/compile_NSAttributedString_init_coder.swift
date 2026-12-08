// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSAttributedString? = NSAttributedString.init(coder:)
    _ = f
    r.record("compiled", true)
}
