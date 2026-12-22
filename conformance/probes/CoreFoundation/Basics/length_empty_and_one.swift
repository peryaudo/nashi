// SPDX-License-Identifier: Apache-2.0
// U5: the length of empty and one-byte data.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_length_empty_and_one(_ r: Recorder) {
    r.record("empty", CFDataGetLength(Data() as CFData))
    r.record("one", CFDataGetLength(Data([0]) as CFData))
}
