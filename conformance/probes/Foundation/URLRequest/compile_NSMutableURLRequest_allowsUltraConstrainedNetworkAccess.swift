// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_allowsUltraConstrainedNetworkAccess(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, Bool> = \NSMutableURLRequest.allowsUltraConstrainedNetworkAccess
    _ = k
    r.record("compiled", true)
}
