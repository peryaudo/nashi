// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_type_URLSessionDataDelegate(_ r: Recorder) {
    let _: (any URLSessionDataDelegate).Type = (any URLSessionDataDelegate).self
    r.record("compiled", true)
}
