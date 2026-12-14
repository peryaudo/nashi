// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.init(allowsExtendedAttributes:interpretedSyntax:failurePolicy:languageCode:).
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_init_allowsExtendedAttributes_interpretedSyntax_failurePolicy_languageCode(
        _ r: Recorder
    )
{
    let signature:
        (
            Bool, AttributedString.MarkdownParsingOptions.InterpretedSyntax,
            AttributedString.MarkdownParsingOptions.FailurePolicy, String?
        ) -> AttributedString.MarkdownParsingOptions = AttributedString.MarkdownParsingOptions.init(allowsExtendedAttributes:interpretedSyntax:failurePolicy:languageCode:)
    _ = signature
    r.record("compiled", true)
}
