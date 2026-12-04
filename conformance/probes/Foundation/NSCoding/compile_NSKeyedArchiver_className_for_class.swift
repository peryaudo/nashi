// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.className(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_className_for_class(_ r: Recorder) {
    let f: (AnyClass) -> String? = NSKeyedArchiver.className(for:)
    _ = f
    r.record("compiled", true)
}
