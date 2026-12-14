// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_init_defaults(
    _ r: Recorder
) {
    let makeOptions: () -> AttributedString.MarkdownParsingOptions = { .init() }
    _ = makeOptions
    r.record("compiled", true)
}
