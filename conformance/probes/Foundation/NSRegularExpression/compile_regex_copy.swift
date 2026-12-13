// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.copy(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_regex_copy(_ r: Recorder) {
    let f: (NSRegularExpression) -> (NSZone?) -> Any = { x in { z in x.copy(with: z) } }
    _ = f
    r.record("compiled", true)
}
