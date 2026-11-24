// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_init(_ r: Recorder) {
    let reference: () -> URLComponents = URLComponents.init
    _ = reference
    r.record("compiled", true)
}
