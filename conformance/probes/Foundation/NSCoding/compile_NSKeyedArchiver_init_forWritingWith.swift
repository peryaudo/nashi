// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.init(forWritingWith:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_init_forWritingWith(_ r: Recorder) {
    let f: (NSMutableData) -> NSKeyedArchiver = NSKeyedArchiver.init(forWritingWith:)
    _ = f
    r.record("compiled", true)
}
