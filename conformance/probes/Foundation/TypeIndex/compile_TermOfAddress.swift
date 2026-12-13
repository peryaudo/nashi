// SPDX-License-Identifier: Apache-2.0
// Compile probe of TermOfAddress: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_TermOfAddress(_ r: Recorder) {
    let type: Any.Type = TermOfAddress.self
    _ = type
    r.record("compiled", true)
}
