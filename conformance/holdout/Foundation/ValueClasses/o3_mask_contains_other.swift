// SPDX-License-Identifier: Apache-2.0
// O3: fileProtectionMask against two protection constants, read through intersection.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o3_mask_contains_other(_ r: Recorder) {
    let m = NSData.WritingOptions.fileProtectionMask
    r.record("complete", m.intersection(.completeFileProtection) == .completeFileProtection)
    r.record("unless_open", m.intersection(.completeFileProtectionUnlessOpen) == .completeFileProtectionUnlessOpen)
}
