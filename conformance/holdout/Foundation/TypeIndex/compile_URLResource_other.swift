// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLResource as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLResource_other(_ r: Recorder) {
    let type: Any.Type = URLResource.self
    r.record("isType", type == type)
}
