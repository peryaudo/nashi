// SPDX-License-Identifier: Apache-2.0
// E3: the class-side hash against the class object address.
import Foundation
import ProbeKit

private final class E3Sub: NSObject {}

func probe_Foundation_NSObject_e3_class_hash(_ r: Recorder) {
    let addr = Int(bitPattern: Unmanaged.passUnretained(NSObject.self as AnyObject).toOpaque())
    r.record("class_hash_is_address", NSObject.hash() == addr)
    r.record("sub_hash_equals_nsobject", E3Sub.hash() == NSObject.hash())
    r.record("class_hash_stable", NSObject.hash() == NSObject.hash())
}
