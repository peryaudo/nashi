// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSData? = { NSData(coder: $0) }
    _ = f
    r.record("compiled", true)
}
