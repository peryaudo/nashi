// SPDX-License-Identifier: Apache-2.0
// Compile probe of CustomLocalizedStringResourceConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_CustomLocalizedStringResourceConvertible(_ r: Recorder) {
    func check<T: CustomLocalizedStringResourceConvertible>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
