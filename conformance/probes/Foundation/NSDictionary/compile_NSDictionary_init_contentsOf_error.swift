// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(contentsOf:error:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_contentsOf_error(_ r: Recorder) {
    let f: (URL, ()) throws -> NSDictionary = NSDictionary.init(contentsOf:error:)
    _ = f
    r.record("compiled", true)
}
