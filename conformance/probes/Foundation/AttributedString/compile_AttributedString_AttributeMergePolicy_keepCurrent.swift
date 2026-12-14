// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.AttributeMergePolicy.keepCurrent.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_AttributeMergePolicy_keepCurrent(
    _ r: Recorder
) {
    let value: AttributedString.AttributeMergePolicy = .keepCurrent
    _ = value
    r.record("compiled", true)
}
