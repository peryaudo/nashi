// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorCannotDecodeContentData(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorCannotDecodeContentData
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
