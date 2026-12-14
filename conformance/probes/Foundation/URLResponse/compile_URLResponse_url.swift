// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_url(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLResponse, URL?> = \URLResponse.url
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
