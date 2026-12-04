// SPDX-License-Identifier: Apache-2.0
// K3: the three members deprecated in iOS 27.3 build against the oracle's SDK (referenced, not
// called).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k3_deprecated_ios27_3(_ r: Recorder) {
    let a: (NSCoder) -> () throws -> Any? = NSCoder.decodeTopLevelObject
    let b: (NSCoder) -> (String) throws -> Any? = NSCoder.decodeTopLevelObject(forKey:)
    let c: (NSCoder) -> (UnsafePointer<CChar>, UnsafeMutableRawPointer) -> Void = NSCoder.decodeValue(ofObjCType:at:)
    _ = (a, b, c)
    r.record("built", 3)
}
