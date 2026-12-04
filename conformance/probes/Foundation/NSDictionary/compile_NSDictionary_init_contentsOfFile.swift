// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(contentsOfFile:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_contentsOfFile(_ r: Recorder) {
    let f: (String) -> NSDictionary? = NSDictionary.init(contentsOfFile:)
    _ = f
    r.record("compiled", true)
}
