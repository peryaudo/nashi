// SPDX-License-Identifier: Apache-2.0
// O3: fileProtectionMask contains completeFileProtectionWhenUserInactive.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o3_mask_contains_when_inactive(_ r: Recorder) {
    r.record("contains", NSData.WritingOptions.fileProtectionMask.contains(.completeFileProtectionWhenUserInactive))
}
