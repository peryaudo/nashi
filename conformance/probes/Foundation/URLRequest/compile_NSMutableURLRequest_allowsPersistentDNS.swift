// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_allowsPersistentDNS(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, Bool> = \NSMutableURLRequest.allowsPersistentDNS
    _ = k
    r.record("compiled", true)
}
