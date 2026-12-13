// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_allowsUltraConstrainedNetworkAccess(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, Bool> = \URLRequest.allowsUltraConstrainedNetworkAccess
    _ = k
    r.record("compiled", true)
}
