// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_init(_ r: Recorder) {
    let f: () -> NSKeyedUnarchiver = NSKeyedUnarchiver.init
    _ = f
    r.record("compiled", true)
}
