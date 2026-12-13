// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSLogv(_:_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_compile_func_NSLogv(_ r: Recorder) {
    let ref = NSLogv(_:_:)
    _ = ref
    r.record("compiled", true)
}
