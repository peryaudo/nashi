// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_Options_init(_ r: Recorder) {
    let make: () -> ISO8601DateFormatter.Options = ISO8601DateFormatter.Options.init
    _ = make
    r.record("compiled", true)
}
