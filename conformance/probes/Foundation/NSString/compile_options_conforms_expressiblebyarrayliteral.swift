// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_options_conforms_expressiblebyarrayliteral(_ r: Recorder) {
    func require<T: ExpressibleByArrayLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSString.CompareOptions.self))
}
