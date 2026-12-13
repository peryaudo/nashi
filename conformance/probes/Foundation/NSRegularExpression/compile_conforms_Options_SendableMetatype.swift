// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options:SendableMetatype.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_Options_SendableMetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_: T.Type) {}
    require(NSRegularExpression.Options.self)
    r.record("compiled", true)
}
