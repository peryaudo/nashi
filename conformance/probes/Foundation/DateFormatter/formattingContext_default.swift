// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_formattingContext_default(_ r: Recorder) {
    let f = DateFormatter()
    r.record("rawValue", f.formattingContext.rawValue)
    r.record("isUnknown", f.formattingContext == .unknown)
}
