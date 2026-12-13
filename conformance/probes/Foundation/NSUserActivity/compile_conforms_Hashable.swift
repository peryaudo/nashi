// SPDX-License-Identifier: Apache-2.0
// Compile probe of the conformance of NSUserActivity to Hashable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_conforms_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSUserActivity.self))
    r.record("compiled", true)
}
