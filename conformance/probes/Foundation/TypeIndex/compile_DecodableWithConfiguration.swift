// SPDX-License-Identifier: Apache-2.0
// Compile probe of DecodableWithConfiguration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DecodableWithConfiguration(_ r: Recorder) {
    func check<T: DecodableWithConfiguration>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
