// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_init_string(_ r: Recorder) {
    let reference: (String) -> NSURLComponents? = NSURLComponents.init(string:)
    _ = reference
    r.record("compiled", true)
}
