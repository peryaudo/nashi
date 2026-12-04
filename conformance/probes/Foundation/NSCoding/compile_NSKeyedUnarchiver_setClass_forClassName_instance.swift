// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.setClass(_:forClassName:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_setClass_forClassName_instance(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (AnyClass?, String) -> Void = NSKeyedUnarchiver.setClass(_:forClassName:)
    _ = f
    r.record("compiled", true)
}
