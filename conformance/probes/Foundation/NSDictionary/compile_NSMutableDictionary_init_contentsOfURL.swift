// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(contentsOfURL:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init_contentsOfURL(_ r: Recorder) {
    let f: (URL) -> NSMutableDictionary? = NSMutableDictionary.init(contentsOfURL:)
    _ = f
    r.record("compiled", true)
}
