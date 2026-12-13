// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSConvertHostDoubleToSwapped(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSConvertHostDoubleToSwapped(_ r: Recorder) {
    let ref = NSConvertHostDoubleToSwapped(_:)
    _ = ref
    r.record("compiled", true)
}
