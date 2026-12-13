// SPDX-License-Identifier: Apache-2.0
// Compile probe of XMLParserDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_XMLParserDelegate(_ r: Recorder) {
    let type: Any.Type = (any XMLParserDelegate).self
    _ = type
    r.record("compiled", true)
}
