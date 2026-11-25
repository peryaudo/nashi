// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_secureCoding_supportsSecureCoding(_ r: Recorder) {
    r.record("supportsSecureCoding", ISO8601DateFormatter.supportsSecureCoding)
}
