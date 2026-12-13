// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_init_from(_ r: Recorder) {
    let f: (any Decoder) throws -> DateComponents = DateComponents.init(from:)
    _ = f
    r.record("compiled", true)
}
