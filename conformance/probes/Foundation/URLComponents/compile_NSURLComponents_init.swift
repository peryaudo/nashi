// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_init(_ r: Recorder) {
    let reference: () -> NSURLComponents = NSURLComponents.init
    _ = reference
    r.record("compiled", true)
}
