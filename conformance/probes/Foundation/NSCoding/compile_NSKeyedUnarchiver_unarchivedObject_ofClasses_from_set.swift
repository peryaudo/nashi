// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedObject(ofClasses:from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedObject_ofClasses_from_set(_ r: Recorder) {
    let f: (Set<AnyHashable>, Data) throws -> Any = NSKeyedUnarchiver.unarchivedObject(ofClasses:from:)
    _ = f
    r.record("compiled", true)
}
