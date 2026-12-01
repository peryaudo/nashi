// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_init_domain_code_userInfo(_ r: Recorder) {
    let f: (String, Int, [String: Any]?) -> NSError = NSError.init(domain:code:userInfo:)
    _ = f
    r.record("compiled", true)
}
