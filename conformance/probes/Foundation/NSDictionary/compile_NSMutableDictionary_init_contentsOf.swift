// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(contentsOf:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init_contentsOf(_ r: Recorder) {
    let f: (URL) -> NSMutableDictionary? = NSMutableDictionary.init(contentsOf:)
    _ = f
    r.record("compiled", true)
}
