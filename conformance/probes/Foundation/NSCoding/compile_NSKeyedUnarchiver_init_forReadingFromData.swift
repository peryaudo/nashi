// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.init(forReadingFromData:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_init_forReadingFromData(_ r: Recorder) {
    let f: (Data) throws -> NSKeyedUnarchiver = NSKeyedUnarchiver.init(forReadingFromData:)
    _ = f
    r.record("compiled", true)
}
