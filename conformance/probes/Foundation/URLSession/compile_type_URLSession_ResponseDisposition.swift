// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSession_ResponseDisposition(_ r: Recorder) {
    let _: URLSession.ResponseDisposition.Type = URLSession.ResponseDisposition.self
    r.record("compiled", true)
}
