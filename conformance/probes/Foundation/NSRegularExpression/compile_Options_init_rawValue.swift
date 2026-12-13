// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSRegularExpression.Options = NSRegularExpression.Options.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
