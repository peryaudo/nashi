// SPDX-License-Identifier: Apache-2.0
// U33.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_supports_secure_coding(_ r: Recorder) {
    r.record("supports", NSTimeZone.supportsSecureCoding)
}
