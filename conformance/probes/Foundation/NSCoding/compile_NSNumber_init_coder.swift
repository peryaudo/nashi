// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSNumber.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSNumber_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSNumber? = NSNumber.init(coder:)
    _ = f
    r.record("compiled", true)
}
