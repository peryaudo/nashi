// SPDX-License-Identifier: Apache-2.0
// Compile probe of the OptionSet conformance of JSONSerialization.ReadingOptions.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_conforms_ReadingOptions_OptionSet(_ r: Recorder) {
    func require<T: OptionSet>(_: T.Type) {}
    require(JSONSerialization.ReadingOptions.self)
    r.record("compiled", true)
}
