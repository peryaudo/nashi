// SPDX-License-Identifier: Apache-2.0
// Compile probe of InputStream: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_InputStream(_ r: Recorder) {
    let type: AnyObject.Type = InputStream.self
    _ = type
    r.record("compiled", true)
}
