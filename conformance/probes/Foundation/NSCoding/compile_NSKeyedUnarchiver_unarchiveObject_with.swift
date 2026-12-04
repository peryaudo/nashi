// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchiveObject(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchiveObject_with(_ r: Recorder) {
    let f: (Data) -> Any? = NSKeyedUnarchiver.unarchiveObject(with:)
    _ = f
    r.record("compiled", true)
}
