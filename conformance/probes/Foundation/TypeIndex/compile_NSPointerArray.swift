// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPointerArray: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSPointerArray(_ r: Recorder) {
    let type: AnyObject.Type = NSPointerArray.self
    _ = type
    r.record("compiled", true)
}
