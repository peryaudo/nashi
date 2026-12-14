// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorCannotFindHost(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorCannotFindHost
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
