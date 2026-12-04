// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.finishEncoding(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_finishEncoding(_ r: Recorder) {
    let f: (NSKeyedArchiver) -> () -> Void = NSKeyedArchiver.finishEncoding
    _ = f
    r.record("compiled", true)
}
