// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_allowsCellularAccess(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, Bool> = \URLRequest.allowsCellularAccess
    _ = k
    r.record("compiled", true)
}
