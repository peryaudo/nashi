// SPDX-License-Identifier: Apache-2.0
// Unspecified (N9): the raw values of the file-protection writing options, recorded whole.
import Foundation
import ProbeKit

func probe_Foundation_Data_option_raw_values_writing_file_protection(_ r: Recorder) {
    r.record("noFileProtection", Int(Data.WritingOptions.noFileProtection.rawValue))
    r.record("completeFileProtection", Int(Data.WritingOptions.completeFileProtection.rawValue))
    r.record("completeFileProtectionUnlessOpen",
             Int(Data.WritingOptions.completeFileProtectionUnlessOpen.rawValue))
    r.record("completeFileProtectionUntilFirstUserAuthentication",
             Int(Data.WritingOptions.completeFileProtectionUntilFirstUserAuthentication.rawValue))
    r.record("fileProtectionMask", Int(Data.WritingOptions.fileProtectionMask.rawValue))
}
