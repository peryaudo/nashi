// SPDX-License-Identifier: Apache-2.0
// R1: supportsSecureCoding of NSData, NSMutableData and NSDate.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_r1_supports_secure_coding(_ r: Recorder) {
    r.record("nsdata", NSData.supportsSecureCoding)
    r.record("nsmutabledata", NSMutableData.supportsSecureCoding)
    r.record("nsdate", NSDate.supportsSecureCoding)
}
