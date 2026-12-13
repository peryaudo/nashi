// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_allowsConstrainedNetworkAccess(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, Bool> = \URLRequest.allowsConstrainedNetworkAccess
    _ = k
    r.record("compiled", true)
}
