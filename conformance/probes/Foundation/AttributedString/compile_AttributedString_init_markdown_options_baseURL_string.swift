// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(markdown:options:baseURL:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_markdown_options_baseURL_string(
    _ r: Recorder
) {
    let signature: (String, AttributedString.MarkdownParsingOptions, URL?) throws -> AttributedString =
        AttributedString.init(markdown:options:baseURL:)
    _ = signature
    r.record("compiled", true)
}
