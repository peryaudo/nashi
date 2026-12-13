// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSTextCheckingResult_other(_ r: Recorder) {
    let type: Any.Type = NSTextCheckingResult.self
    r.record("isType", type == type)
}
