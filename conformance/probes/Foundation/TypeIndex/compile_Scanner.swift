// SPDX-License-Identifier: Apache-2.0
// Compile probe of Scanner: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Scanner(_ r: Recorder) {
    let type: AnyObject.Type = Scanner.self
    _ = type
    r.record("compiled", true)
}
