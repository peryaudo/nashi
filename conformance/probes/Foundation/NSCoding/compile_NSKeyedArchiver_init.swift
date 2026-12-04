// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_init(_ r: Recorder) {
    let f: () -> NSKeyedArchiver = NSKeyedArchiver.init
    _ = f
    r.record("compiled", true)
}
