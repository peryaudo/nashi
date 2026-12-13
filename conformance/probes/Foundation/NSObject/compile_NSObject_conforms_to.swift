// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.conforms(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_conforms_to(_ r: Recorder) {
    let f: (Protocol) -> Bool = { NSObject.conforms(to: $0) }
    _ = f
    r.record("compiled", true)
}
