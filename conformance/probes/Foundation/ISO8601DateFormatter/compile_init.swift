// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_init(_ r: Recorder) {
    let make: () -> ISO8601DateFormatter = ISO8601DateFormatter.init
    _ = make
    r.record("compiled", true)
}
