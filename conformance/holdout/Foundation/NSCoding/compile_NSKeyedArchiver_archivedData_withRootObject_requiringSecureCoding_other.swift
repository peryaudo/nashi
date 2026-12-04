// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:), in another form than the public probe compile_NSKeyedArchiver_archivedData_withRootObject_requiringSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_archivedData_withRootObject_requiringSecureCoding_other(_ r: Recorder) {
    let f: (NSString, Bool) throws -> Data = NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)
    _ = f
    r.record("compiled", true)
}
