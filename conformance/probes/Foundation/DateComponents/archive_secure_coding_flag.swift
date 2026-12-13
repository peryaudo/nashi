// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_secure_coding_flag(_ r: Recorder) {
    r.record("supportsSecureCoding", NSDateComponents.supportsSecureCoding)
}
