// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options:RawRepresentable.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_conforms_Options_RawRepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_: T.Type) {}
    require(NSRegularExpression.Options.self)
    r.record("compiled", true)
}
