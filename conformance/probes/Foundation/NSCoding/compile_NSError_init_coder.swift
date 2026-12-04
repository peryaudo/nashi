// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSError.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSError_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSError? = NSError.init(coder:)
    _ = f
    r.record("compiled", true)
}
