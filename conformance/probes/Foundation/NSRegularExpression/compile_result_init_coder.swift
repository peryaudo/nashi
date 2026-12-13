// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.init(coder:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSTextCheckingResult? = NSTextCheckingResult.init(coder:)
    _ = f
    r.record("compiled", true)
}
