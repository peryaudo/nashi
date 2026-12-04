// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedObject(ofClass:from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedObject_ofClass_from(_ r: Recorder) {
    let f: (NSString.Type, Data) throws -> NSString? = NSKeyedUnarchiver.unarchivedObject(ofClass:from:)
    _ = f
    r.record("compiled", true)
}
