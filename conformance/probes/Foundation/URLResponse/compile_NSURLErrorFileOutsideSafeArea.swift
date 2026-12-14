// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorFileOutsideSafeArea(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorFileOutsideSafeArea
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
