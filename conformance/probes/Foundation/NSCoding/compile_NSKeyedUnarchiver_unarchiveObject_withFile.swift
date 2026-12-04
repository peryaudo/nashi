// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchiveObject(withFile:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchiveObject_withFile(_ r: Recorder) {
    let f: (String) -> Any? = NSKeyedUnarchiver.unarchiveObject(withFile:)
    _ = f
    r.record("compiled", true)
}
