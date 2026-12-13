// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.replacementString(for:in:offset:template:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_replacementString(_ r: Recorder) {
    let f: (NSRegularExpression) -> (NSTextCheckingResult, String, Int, String) -> String = { x in { m, s, o, t in x.replacementString(for: m, in: s, offset: o, template: t) } }
    _ = f
    r.record("compiled", true)
}
