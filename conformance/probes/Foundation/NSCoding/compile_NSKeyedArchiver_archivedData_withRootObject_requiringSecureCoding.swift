// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_archivedData_withRootObject_requiringSecureCoding(_ r: Recorder) {
    let f: (Any, Bool) throws -> Data = NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)
    _ = f
    r.record("compiled", true)
}
