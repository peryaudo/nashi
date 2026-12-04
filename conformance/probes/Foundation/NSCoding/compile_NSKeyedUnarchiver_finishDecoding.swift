// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.finishDecoding(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_finishDecoding(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> () -> Void = NSKeyedUnarchiver.finishDecoding
    _ = f
    r.record("compiled", true)
}
