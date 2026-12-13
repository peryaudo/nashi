// SPDX-License-Identifier: Apache-2.0
// Compile probe of CustomLocalizedStringResourceConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_CustomLocalizedStringResourceConvertible(_ r: Recorder) {
    let type: Any.Type = (any CustomLocalizedStringResourceConvertible).self
    _ = type
    r.record("compiled", true)
}
