// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_encode_to(_ r: Recorder) {
    let f: (DateComponents) -> (any Encoder) throws -> Void = DateComponents.encode(to:)
    _ = f
    r.record("compiled", true)
}
