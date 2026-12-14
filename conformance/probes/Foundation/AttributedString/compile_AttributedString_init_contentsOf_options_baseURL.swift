// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(contentsOf:options:baseURL:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_contentsOf_options_baseURL(_ r: Recorder)
{
    let signature: (URL, AttributedString.MarkdownParsingOptions, URL?) throws -> AttributedString =
        AttributedString.init(contentsOf:options:baseURL:)
    _ = signature
    r.record("compiled", true)
}
