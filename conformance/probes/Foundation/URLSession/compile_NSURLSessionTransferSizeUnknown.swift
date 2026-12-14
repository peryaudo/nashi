// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_NSURLSessionTransferSizeUnknown(_ r: Recorder) {
    func check() { let _: Int64 = NSURLSessionTransferSizeUnknown }
    _ = check
    r.record("compiled", true)
}
