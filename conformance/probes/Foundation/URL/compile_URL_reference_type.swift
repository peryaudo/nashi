// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_URL_reference_type(_ r: Recorder) {
    func need<T: ReferenceConvertible>(_: T.Type) {}
    need(URL.self)
    let reference: NSURL.Type = URL.ReferenceType.self
    _ = reference
    r.record("compiled", true)
}
