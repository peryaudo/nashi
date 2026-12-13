// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSConvertSwappedFloatToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSConvertSwappedFloatToHost(_ r: Recorder) {
    let ref = NSConvertSwappedFloatToHost(_:)
    _ = ref
    r.record("compiled", true)
}
