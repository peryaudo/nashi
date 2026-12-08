// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.WritingOptions.completeFileProtectionWhenUserInactive.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_writing_complete_file_protection_when_user_inactive(_ r: Recorder) {
    r.record("raw", Int(NSData.WritingOptions.completeFileProtectionWhenUserInactive.rawValue))
}
