// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.init(coder:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_regex_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSRegularExpression? = NSRegularExpression.init(coder:)
    _ = f
    r.record("compiled", true)
}
