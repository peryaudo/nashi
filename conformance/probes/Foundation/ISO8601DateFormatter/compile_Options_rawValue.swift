// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_Options_rawValue(_ r: Recorder) {
    let path: KeyPath<ISO8601DateFormatter.Options, UInt> = \ISO8601DateFormatter.Options.rawValue
    _ = path
    r.record("compiled", true)
}
