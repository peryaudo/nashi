// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.MarkdownParsingOptions.languageCode.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_languageCode(
    _ r: Recorder
) {
    let signature: (AttributedString.MarkdownParsingOptions) -> String? = { $0.languageCode }
    _ = signature
    let setter: (inout AttributedString.MarkdownParsingOptions, String?) -> Void = { $0.languageCode = $1 }
    _ = setter
    r.record("compiled", true)
}
