// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_class_InputStream(_ r: Recorder) {
    let t: InputStream.Type = InputStream.self
    _ = t
    r.record("compiled", true)
}
