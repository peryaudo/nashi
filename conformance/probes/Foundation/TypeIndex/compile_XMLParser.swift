// SPDX-License-Identifier: Apache-2.0
// Compile probe of XMLParser: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_XMLParser(_ r: Recorder) {
    let type: AnyObject.Type = XMLParser.self
    _ = type
    r.record("compiled", true)
}
