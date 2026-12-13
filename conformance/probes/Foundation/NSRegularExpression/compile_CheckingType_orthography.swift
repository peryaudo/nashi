// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.orthography.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_orthography(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.orthography
    _ = value
    r.record("compiled", true)
}
