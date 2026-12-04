// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortOptions.init(rawValue:), in another form than the public probe compile_NSSortOptions_init_rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSSortOptions_init_rawValue_other(_ r: Recorder) {
    let value: NSSortOptions = NSSortOptions(rawValue: 0)
    _ = value
    r.record("compiled", true)
}
