// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_nsusercancellederror_value(_ r: Recorder) {
    let constant: Int = Foundation.NSUserCancelledError
    let code = CocoaError.Code.userCancelled.rawValue
    r.record("constant", constant)
    r.record("cocoa_code", code)
    r.record("equal", constant == code)
}
