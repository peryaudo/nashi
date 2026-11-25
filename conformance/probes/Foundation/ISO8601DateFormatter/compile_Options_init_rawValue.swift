// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_Options_init_rawValue(_ r: Recorder) {
    let make: (UInt) -> ISO8601DateFormatter.Options = ISO8601DateFormatter.Options.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
