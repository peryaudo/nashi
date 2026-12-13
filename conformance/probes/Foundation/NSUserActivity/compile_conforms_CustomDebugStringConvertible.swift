// SPDX-License-Identifier: Apache-2.0
// Compile probe of the conformance of NSUserActivity to CustomDebugStringConvertible: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_conforms_CustomDebugStringConvertible(_ r: Recorder) {
    func require<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSUserActivity.self))
    r.record("compiled", true)
}
