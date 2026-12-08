// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOf:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOf(_ r: Recorder) {
    let f: (URL) -> NSData? = { NSData(contentsOf: $0) }
    _ = f
    r.record("compiled", true)
}
