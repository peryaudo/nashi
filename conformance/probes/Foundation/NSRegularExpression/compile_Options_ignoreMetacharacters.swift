// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.Options.ignoreMetacharacters.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_Options_ignoreMetacharacters(_ r: Recorder) {
    let value: NSRegularExpression.Options = NSRegularExpression.Options.ignoreMetacharacters
    _ = value
    r.record("compiled", true)
}
