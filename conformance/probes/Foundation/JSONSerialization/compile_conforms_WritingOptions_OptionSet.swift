// SPDX-License-Identifier: Apache-2.0
// Compile probe of the OptionSet conformance of JSONSerialization.WritingOptions.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_conforms_WritingOptions_OptionSet(_ r: Recorder) {
    func require<T: OptionSet>(_: T.Type) {}
    require(JSONSerialization.WritingOptions.self)
    r.record("compiled", true)
}
