// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.WritingOptions.fileProtectionMask.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_writing_file_protection_mask(_ r: Recorder) {
    r.record("raw", Int(NSData.WritingOptions.fileProtectionMask.rawValue))
}
