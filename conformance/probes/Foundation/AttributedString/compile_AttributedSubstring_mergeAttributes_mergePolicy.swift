// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.mergeAttributes(_:mergePolicy:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_mergeAttributes_mergePolicy(_ r: Recorder)
{
    let signature:
        (inout AttributedSubstring, AttributeContainer, AttributedString.AttributeMergePolicy) -> Void = {
            $0.mergeAttributes($1, mergePolicy: $2)
        }
    _ = signature
    r.record("compiled", true)
}
