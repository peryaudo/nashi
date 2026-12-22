// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFDataGetLength.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_compile_CFDataGetLength(_ r: Recorder) {
    let _: (CFData?) -> CFIndex = { CFDataGetLength($0) }
    r.record("compiled", true)
}
