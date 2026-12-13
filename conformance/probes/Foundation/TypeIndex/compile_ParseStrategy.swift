// SPDX-License-Identifier: Apache-2.0
// Compile probe of ParseStrategy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ParseStrategy(_ r: Recorder) {
    func check<T: ParseStrategy>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
