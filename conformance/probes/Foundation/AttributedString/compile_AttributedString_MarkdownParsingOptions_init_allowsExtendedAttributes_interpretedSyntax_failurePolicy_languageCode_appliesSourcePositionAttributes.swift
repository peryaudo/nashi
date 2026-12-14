// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.init(allowsExtendedAttributes:interpretedSyntax:failurePolicy:languageCode:appliesSourcePositionAttributes:).
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_init_allowsExtendedAttributes_interpretedSyntax_failurePolicy_languageCode_appliesSourcePositionAttributes(
        _ r: Recorder
    )
{
    let signature:
        (
            Bool, AttributedString.MarkdownParsingOptions.InterpretedSyntax,
            AttributedString.MarkdownParsingOptions.FailurePolicy, String?, Bool
        ) -> AttributedString.MarkdownParsingOptions = AttributedString.MarkdownParsingOptions.init(allowsExtendedAttributes:interpretedSyntax:failurePolicy:languageCode:appliesSourcePositionAttributes:)
    _ = signature
    r.record("compiled", true)
}
