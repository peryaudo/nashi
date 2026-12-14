// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(markdown:including:options:baseURL:).
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_init_markdown_including_options_baseURL_string_scope_path(
        _ r: Recorder
    )
{
    let signature:
        (
            String, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>,
            AttributedString.MarkdownParsingOptions, URL?
        ) throws -> AttributedString = AttributedString.init(markdown:including:options:baseURL:)
    _ = signature
    r.record("compiled", true)
}
