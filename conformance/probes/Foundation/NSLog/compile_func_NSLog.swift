// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSLog(_:_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_compile_func_NSLog(_ r: Recorder) {
    let ref = NSLog(_:_:)
    _ = ref
    r.record("compiled", true)
}
