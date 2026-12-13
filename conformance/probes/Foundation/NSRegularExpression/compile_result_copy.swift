// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.copy(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_copy(_ r: Recorder) {
    let f: (NSTextCheckingResult) -> (NSZone?) -> Any = { x in { z in x.copy(with: z) } }
    _ = f
    r.record("compiled", true)
}
