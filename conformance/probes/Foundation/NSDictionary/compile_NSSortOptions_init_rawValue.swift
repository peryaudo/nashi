// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSSortOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSSortOptions = NSSortOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
