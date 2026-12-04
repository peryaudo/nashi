// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSString.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSString_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSString? = NSString.init(coder:)
    _ = f
    r.record("compiled", true)
}
