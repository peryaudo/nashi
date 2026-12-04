// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.archivedData(withRootObject:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_archivedData_withRootObject(_ r: Recorder) {
    let f: (Any) -> Data = NSKeyedArchiver.archivedData(withRootObject:)
    _ = f
    r.record("compiled", true)
}
