// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortOptions:ExpressibleByArrayLiteral: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSSortOptions_conforms_expressiblebyarrayliteral(_ r: Recorder) {
    func require<T: ExpressibleByArrayLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSSortOptions.self))
}
