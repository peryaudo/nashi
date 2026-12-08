// SPDX-License-Identifier: Apache-2.0
// O3: fileProtectionMask against each protection constant: whether the mask contains it.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o3_mask_contains(_ r: Recorder) {
    let m = NSData.WritingOptions.fileProtectionMask
    r.record("no", m.contains(.noFileProtection))
    r.record("complete", m.contains(.completeFileProtection))
    r.record("unless_open", m.contains(.completeFileProtectionUnlessOpen))
    r.record("until_first", m.contains(.completeFileProtectionUntilFirstUserAuthentication))
}
