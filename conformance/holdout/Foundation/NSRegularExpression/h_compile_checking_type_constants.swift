// SPDX-License-Identifier: Apache-2.0
// Compile: constants of NSTextCheckingResult.CheckingType.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_checking_type_constants(_ r: Recorder) {
    let set: NSTextCheckingResult.CheckingType = [.link, .regularExpression]
    _ = set.rawValue
    r.record("compiled", true)
}
