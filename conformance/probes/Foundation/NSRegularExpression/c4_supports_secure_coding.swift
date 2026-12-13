// SPDX-License-Identifier: Apache-2.0
// C4: supportsSecureCoding of both classes.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c4_supports_secure_coding(_ r: Recorder) {
    r.record("expression", NSRegularExpression.supportsSecureCoding)
    r.record("result", NSTextCheckingResult.supportsSecureCoding)
}
