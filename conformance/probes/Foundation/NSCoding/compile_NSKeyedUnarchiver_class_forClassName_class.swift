// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.class(forClassName:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_class_forClassName_class(_ r: Recorder) {
    let f: (String) -> AnyClass? = NSKeyedUnarchiver.`class`(forClassName:)
    _ = f
    r.record("compiled", true)
}
