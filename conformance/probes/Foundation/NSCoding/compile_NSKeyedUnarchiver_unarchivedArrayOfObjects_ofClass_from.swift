// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass:from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedArrayOfObjects_ofClass_from(_ r: Recorder) {
    let f: (NSString.Type, Data) throws -> [NSString]? = NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass:from:)
    _ = f
    r.record("compiled", true)
}
