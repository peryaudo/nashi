// SPDX-License-Identifier: Apache-2.0
// Compile probe of InputStream: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_InputStream(_ r: Recorder) {
    let t: InputStream.Type = InputStream.self
    let u: Stream.Type = InputStream.self
    _ = (t, u)
    r.record("compiled", true)
}
