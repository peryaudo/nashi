// SPDX-License-Identifier: Apache-2.0
// Compile probe of ParseableFormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ParseableFormatStyle(_ r: Recorder) {
    func check<T: ParseableFormatStyle>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
