// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSGetSizeAndAlignment(_:_:_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSGetSizeAndAlignment(_ r: Recorder) {
    let ref = NSGetSizeAndAlignment(_:_:_:)
    _ = ref
    r.record("compiled", true)
}
