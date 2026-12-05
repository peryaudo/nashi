// SPDX-License-Identifier: Apache-2.0
// R4: NSArray.supportsSecureCoding and NSMutableArray.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_r4_supports_secure_coding(_ r: Recorder) {
    r.record("nsarray", NSArray.supportsSecureCoding)
    r.record("nsmutablearray", NSMutableArray.supportsSecureCoding)
}
