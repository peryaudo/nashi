// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary:NSFastEnumeration: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_conforms_nsfastenumeration(_ r: Recorder) {
    func require<T: NSFastEnumeration>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableDictionary.self))
}
