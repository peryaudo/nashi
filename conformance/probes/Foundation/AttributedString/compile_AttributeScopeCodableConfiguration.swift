// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopeCodableConfiguration.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopeCodableConfiguration(_ r: Recorder) {
    let type: Any.Type = AttributeScopeCodableConfiguration.self
    _ = type
    r.record("compiled", true)
}
