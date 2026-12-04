// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedObject(ofClass:from:), in another form than the public probe compile_NSKeyedUnarchiver_unarchivedObject_ofClass_from.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedObject_ofClass_from_other(_ r: Recorder) {
    let f: (NSNumber.Type, Data) throws -> NSNumber? = NSKeyedUnarchiver.unarchivedObject(ofClass:from:)
    _ = f
    r.record("compiled", true)
}
