// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSDate? = { NSDate(coder: $0) }
    _ = f
    r.record("compiled", true)
}
