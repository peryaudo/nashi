// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_alias_MutableURLRequest(_ r: Recorder) {
    let t: MutableURLRequest.Type = NSMutableURLRequest.self
    _ = t
    r.record("compiled", true)
}
