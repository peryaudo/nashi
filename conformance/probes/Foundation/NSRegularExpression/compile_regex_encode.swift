// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.encode(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_regex_encode(_ r: Recorder) {
    let f: (NSRegularExpression) -> (NSCoder) -> Void = { x in { c in x.encode(with: c) } }
    _ = f
    r.record("compiled", true)
}
