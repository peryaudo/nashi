// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
import Security

func probe_Foundation_URLResponse_compile_URLError_failureURLPeerTrust(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLError, SecTrust?> = \URLError.failureURLPeerTrust
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
