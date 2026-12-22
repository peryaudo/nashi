// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFBooleanGetTypeID.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_compile_CFBooleanGetTypeID(_ r: Recorder) {
    let _: () -> CFTypeID = CFBooleanGetTypeID
    r.record("compiled", true)
}
