// SPDX-License-Identifier: Apache-2.0
// Compile probe of LengthFormatter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_LengthFormatter(_ r: Recorder) {
    let type: AnyObject.Type = LengthFormatter.self
    _ = type
    r.record("compiled", true)
}
