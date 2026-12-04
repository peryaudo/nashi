// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.init(forReadingWithData:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_init_forReadingWithData(_ r: Recorder) {
    let f: (Data) -> NSKeyedUnarchiver = NSKeyedUnarchiver.init(forReadingWithData:)
    _ = f
    r.record("compiled", true)
}
