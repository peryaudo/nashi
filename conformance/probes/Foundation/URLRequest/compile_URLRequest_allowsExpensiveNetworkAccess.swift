// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_allowsExpensiveNetworkAccess(_ r: Recorder) {
    let k: WritableKeyPath<URLRequest, Bool> = \URLRequest.allowsExpensiveNetworkAccess
    _ = k
    r.record("compiled", true)
}
