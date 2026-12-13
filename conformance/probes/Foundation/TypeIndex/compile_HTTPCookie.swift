// SPDX-License-Identifier: Apache-2.0
// Compile probe of HTTPCookie: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_HTTPCookie(_ r: Recorder) {
    let type: AnyObject.Type = HTTPCookie.self
    _ = type
    r.record("compiled", true)
}
