// SPDX-License-Identifier: Apache-2.0
// Compile probe of FormatStyle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FormatStyle(_ r: Recorder) {
    func check<T: FormatStyle>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
