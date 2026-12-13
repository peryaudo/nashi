// SPDX-License-Identifier: Apache-2.0
// Compile probe of OutputStream: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_OutputStream(_ r: Recorder) {
    let t: OutputStream.Type = OutputStream.self
    let u: Stream.Type = OutputStream.self
    _ = (t, u)
    r.record("compiled", true)
}
