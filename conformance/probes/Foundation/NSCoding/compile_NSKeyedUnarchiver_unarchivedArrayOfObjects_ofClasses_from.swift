// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClasses:from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedArrayOfObjects_ofClasses_from(_ r: Recorder) {
    let f: ([AnyClass], Data) throws -> [Any]? = NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClasses:from:)
    _ = f
    r.record("compiled", true)
}
