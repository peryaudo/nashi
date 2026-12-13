// SPDX-License-Identifier: Apache-2.0
// Compile probe of the conformance of NSUserActivity to CustomStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_conforms_CustomStringConvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSUserActivity.self))
    r.record("compiled", true)
}
