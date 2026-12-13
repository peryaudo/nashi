// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLSessionTask as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLSessionTask_other(_ r: Recorder) {
    let type: Any.Type = URLSessionTask.self
    r.record("isType", type == type)
}
