// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_requiresDNSSECValidation(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, Bool> = \NSMutableURLRequest.requiresDNSSECValidation
    _ = k
    r.record("compiled", true)
}
