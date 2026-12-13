// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLResponse as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLResponse_other(_ r: Recorder) {
    let type: Any.Type = URLResponse.self
    r.record("isType", type == type)
}
