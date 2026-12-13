// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_rawValue(_ r: Recorder) {
    let path: KeyPath<NSRegularExpression.Options, UInt> = \NSRegularExpression.Options.rawValue
    _ = path
    r.record("compiled", true)
}
