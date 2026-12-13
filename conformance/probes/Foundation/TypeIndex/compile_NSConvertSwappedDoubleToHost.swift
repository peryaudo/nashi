// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSConvertSwappedDoubleToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSConvertSwappedDoubleToHost(_ r: Recorder) {
    let ref = NSConvertSwappedDoubleToHost(_:)
    _ = ref
    r.record("compiled", true)
}
