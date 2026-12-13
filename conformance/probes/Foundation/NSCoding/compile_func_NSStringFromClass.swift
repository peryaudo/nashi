// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSStringFromClass(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_func_NSStringFromClass(_ r: Recorder) {
    let value: (AnyClass) -> String = NSStringFromClass
    _ = value
    r.record("compiled", true)
}
