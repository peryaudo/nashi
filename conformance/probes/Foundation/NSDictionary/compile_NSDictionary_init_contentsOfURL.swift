// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(contentsOfURL:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_contentsOfURL(_ r: Recorder) {
    let f: (URL) -> NSDictionary? = NSDictionary.init(contentsOfURL:)
    _ = f
    r.record("compiled", true)
}
