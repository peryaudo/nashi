// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.AttributesSlice1.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_AttributesSlice1(_ r: Recorder) {
    let type: Any.Type = AttributedString.Runs.AttributesSlice1<
        AttributeScopes.FoundationAttributes.LinkAttribute
    >.self
    _ = type
    r.record("compiled", true)
}
