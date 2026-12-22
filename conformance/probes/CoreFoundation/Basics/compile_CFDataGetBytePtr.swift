// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFDataGetBytePtr.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_compile_CFDataGetBytePtr(_ r: Recorder) {
    let _: (CFData?) -> UnsafePointer<UInt8>? = { CFDataGetBytePtr($0) }
    r.record("compiled", true)
}
