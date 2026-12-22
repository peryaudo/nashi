// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFDataGetTypeID.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_compile_CFDataGetTypeID(_ r: Recorder) {
    let _: () -> CFTypeID = CFDataGetTypeID
    r.record("compiled", true)
}
