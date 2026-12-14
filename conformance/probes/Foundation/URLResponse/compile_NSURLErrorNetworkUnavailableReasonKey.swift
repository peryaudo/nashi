// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorNetworkUnavailableReasonKey(_ r: Recorder) {
    func checkDeclaration() {
        let _: String = NSURLErrorNetworkUnavailableReasonKey
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
