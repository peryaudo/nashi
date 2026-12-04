// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.className(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_className_for_instance(_ r: Recorder) {
    let f: (NSKeyedArchiver) -> (AnyClass) -> String? = NSKeyedArchiver.className(for:)
    _ = f
    r.record("compiled", true)
}
