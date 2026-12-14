// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_ResponseDisposition_becomeDownload(_ r: Recorder) {
    func check() { let _: URLSession.ResponseDisposition = .becomeDownload }
    _ = check
    r.record("compiled", true)
}
