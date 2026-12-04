// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.setClassName(_:for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_setClassName_for_class(_ r: Recorder) {
    let f: (String?, AnyClass) -> Void = NSKeyedArchiver.setClassName(_:for:)
    _ = f
    r.record("compiled", true)
}
