// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_NSMutableURLRequest_Sendable(_ r: Recorder) {
    let m = NSMutableURLRequest()
    let base: NSURLRequest = m
    r.record("isNSURLRequest", base === m)
}
