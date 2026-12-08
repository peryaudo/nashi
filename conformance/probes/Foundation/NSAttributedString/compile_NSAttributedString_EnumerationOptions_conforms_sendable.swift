// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions:Sendable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_conforms_sendable(_ r: Recorder) {
    func require<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSAttributedString.EnumerationOptions.self))
}
