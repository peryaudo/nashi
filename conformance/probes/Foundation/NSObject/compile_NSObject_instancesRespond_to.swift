// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.instancesRespond(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_instancesRespond_to(_ r: Recorder) {
    let f: (Selector?) -> Bool = { NSObject.instancesRespond(to: $0) }
    _ = f
    r.record("compiled", true)
}
