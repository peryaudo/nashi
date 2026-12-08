// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions:ExpressibleByArrayLiteral: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_conforms_expressiblebyarrayliteral(_ r: Recorder) {
    func require<T: ExpressibleByArrayLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSAttributedString.EnumerationOptions.self))
}
