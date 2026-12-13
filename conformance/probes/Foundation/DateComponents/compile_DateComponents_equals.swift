// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_equals(_ r: Recorder) {
    let f: (DateComponents, DateComponents) -> Bool = (==)
    _ = f
    r.record("compiled", true)
}
