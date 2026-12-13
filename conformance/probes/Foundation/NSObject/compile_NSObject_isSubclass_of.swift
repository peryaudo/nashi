// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.isSubclass(of:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_isSubclass_of(_ r: Recorder) {
    let f: (AnyClass) -> Bool = { NSObject.isSubclass(of: $0) }
    _ = f
    r.record("compiled", true)
}
