// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.AttributeMergePolicy.keepNew.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_AttributeMergePolicy_keepNew(_ r: Recorder) {
    let value: AttributedString.AttributeMergePolicy = .keepNew
    _ = value
    r.record("compiled", true)
}
