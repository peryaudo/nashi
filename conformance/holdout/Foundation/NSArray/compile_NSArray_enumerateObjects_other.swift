// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.enumerateObjects(_:), in another form than the public probe compile_NSArray_enumerateObjects.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_enumerateObjects_other(_ r: Recorder) {
    let f: (NSArray) -> Void = { $0.enumerateObjects({ _, _, _ in }) }
    _ = f
    r.record("compiled", true)
}
