// SPDX-License-Identifier: Apache-2.0
// Compile probe of HTTPCookie as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_HTTPCookie_other(_ r: Recorder) {
    let type: Any.Type = HTTPCookie.self
    r.record("isType", type == type)
}
