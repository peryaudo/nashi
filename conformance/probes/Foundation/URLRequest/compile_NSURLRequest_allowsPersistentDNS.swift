// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_allowsPersistentDNS(_ r: Recorder) {
    let k: KeyPath<NSURLRequest, Bool> = \NSURLRequest.allowsPersistentDNS
    _ = k
    r.record("compiled", true)
}
