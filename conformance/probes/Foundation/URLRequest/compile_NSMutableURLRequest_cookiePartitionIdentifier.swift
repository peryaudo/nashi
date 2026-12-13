// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_cookiePartitionIdentifier(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, String?> = \NSMutableURLRequest.cookiePartitionIdentifier
    _ = k
    r.record("compiled", true)
}
