// SPDX-License-Identifier: Apache-2.0
// C3: rawValue of the two cases of NSCoder.DecodingFailurePolicy.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c3_raw_values(_ r: Recorder) {
    r.record("raise_exception", NSCoder.DecodingFailurePolicy.raiseException.rawValue)
    r.record("set_error_and_return", NSCoder.DecodingFailurePolicy.setErrorAndReturn.rawValue)
}
