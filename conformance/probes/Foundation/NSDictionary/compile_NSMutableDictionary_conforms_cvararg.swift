// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary:CVarArg: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableDictionary.self))
}
