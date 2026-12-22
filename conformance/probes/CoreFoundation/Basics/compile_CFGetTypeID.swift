// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFGetTypeID.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_compile_CFGetTypeID(_ r: Recorder) {
    let _: (CFTypeRef?) -> CFTypeID = { CFGetTypeID($0) }
    r.record("compiled", true)
}
