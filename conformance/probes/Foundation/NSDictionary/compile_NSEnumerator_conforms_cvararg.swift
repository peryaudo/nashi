// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator:CVarArg: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSEnumerator.self))
}
