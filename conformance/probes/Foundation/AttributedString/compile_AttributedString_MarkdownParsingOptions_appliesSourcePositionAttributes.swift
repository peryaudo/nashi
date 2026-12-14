// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.appliesSourcePositionAttributes.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_appliesSourcePositionAttributes(
        _ r: Recorder
    )
{
    let signature: (AttributedString.MarkdownParsingOptions) -> Bool = { $0.appliesSourcePositionAttributes }
    _ = signature
    let setter: (inout AttributedString.MarkdownParsingOptions, Bool) -> Void = {
        $0.appliesSourcePositionAttributes = $1
    }
    _ = setter
    r.record("compiled", true)
}
