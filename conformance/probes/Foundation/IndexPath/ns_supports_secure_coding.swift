// SPDX-License-Identifier: Apache-2.0
// supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_supports_secure_coding(_ r: Recorder) {
    r.record("secure", NSIndexPath.supportsSecureCoding)
}
