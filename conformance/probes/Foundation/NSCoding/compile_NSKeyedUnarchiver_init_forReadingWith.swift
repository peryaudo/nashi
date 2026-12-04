// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.init(forReadingWith:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_init_forReadingWith(_ r: Recorder) {
    let f: (Data) -> NSKeyedUnarchiver = NSKeyedUnarchiver.init(forReadingWith:)
    _ = f
    r.record("compiled", true)
}
