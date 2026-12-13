// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSConvertHostFloatToSwapped(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSConvertHostFloatToSwapped(_ r: Recorder) {
    let ref = NSConvertHostFloatToSwapped(_:)
    _ = ref
    r.record("compiled", true)
}
