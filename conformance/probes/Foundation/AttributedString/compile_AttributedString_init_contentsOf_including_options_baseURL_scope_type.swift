// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(contentsOf:including:options:baseURL:).
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_init_contentsOf_including_options_baseURL_scope_type(
        _ r: Recorder
    )
{
    let signature:
        (URL, AttributeScopes.FoundationAttributes.Type, AttributedString.MarkdownParsingOptions, URL?) throws
            -> AttributedString = AttributedString.init(contentsOf:including:options:baseURL:)
    _ = signature
    r.record("compiled", true)
}
