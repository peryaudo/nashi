// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSMutableDictionary? = NSMutableDictionary.init(coder:)
    _ = f
    r.record("compiled", true)
}
