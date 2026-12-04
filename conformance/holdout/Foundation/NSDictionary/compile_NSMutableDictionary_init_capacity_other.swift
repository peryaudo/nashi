// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.init(capacity:), in another form than the public probe compile_NSMutableDictionary_init_capacity.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_init_capacity_other(_ r: Recorder) {
    let m: NSMutableDictionary = NSMutableDictionary(capacity: 4)
    _ = m
    r.record("compiled", true)
}
