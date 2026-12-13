// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSClassFromString(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_func_NSClassFromString(_ r: Recorder) {
    let f: (String) -> AnyClass? = NSClassFromString
    _ = f
    r.record("compiled", true)
}
