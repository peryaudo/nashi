// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLAuthenticationChallenge as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLAuthenticationChallenge_other(_ r: Recorder) {
    let type: Any.Type = URLAuthenticationChallenge.self
    r.record("isType", type == type)
}
