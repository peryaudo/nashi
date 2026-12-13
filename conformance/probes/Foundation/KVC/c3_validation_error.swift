// SPDX-License-Identifier: Apache-2.0
// C3: the value of NSKeyValueValidationError.
import Foundation
import ProbeKit

func probe_Foundation_KVC_c3_validation_error(_ r: Recorder) {
    r.record("value", NSKeyValueValidationError)
}
