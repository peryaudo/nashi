// SPDX-License-Identifier: Apache-2.0
// Compile probe of the conformance of NSUserActivity to CVarArg: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_conforms_CVarArg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSUserActivity.self))
    r.record("compiled", true)
}
