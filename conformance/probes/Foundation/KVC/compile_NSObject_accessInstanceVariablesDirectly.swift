// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.accessInstanceVariablesDirectly: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVC_compile_NSObject_accessInstanceVariablesDirectly(_ r: Recorder) {
let f: Bool = NSObject.accessInstanceVariablesDirectly
    _ = f
    r.record("compiled", true)
}
