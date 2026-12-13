// SPDX-License-Identifier: Apache-2.0
// Compile probe of HTTPCookieStorage: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_HTTPCookieStorage(_ r: Recorder) {
    let type: AnyObject.Type = HTTPCookieStorage.self
    _ = type
    r.record("compiled", true)
}
