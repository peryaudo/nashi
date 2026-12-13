// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.description(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_description(_ r: Recorder) {
    let f: () -> String = { NSObject.description() }
    _ = f
    r.record("compiled", true)
}
