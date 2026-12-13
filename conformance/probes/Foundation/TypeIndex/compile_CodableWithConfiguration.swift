// SPDX-License-Identifier: Apache-2.0
// Compile probe of CodableWithConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_CodableWithConfiguration(_ r: Recorder) {
    func check<T: CodableWithConfiguration>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
