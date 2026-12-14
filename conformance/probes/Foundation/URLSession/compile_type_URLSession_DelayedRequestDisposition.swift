// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSession_DelayedRequestDisposition(_ r: Recorder) {
    let _: URLSession.DelayedRequestDisposition.Type = URLSession.DelayedRequestDisposition.self
    r.record("compiled", true)
}
