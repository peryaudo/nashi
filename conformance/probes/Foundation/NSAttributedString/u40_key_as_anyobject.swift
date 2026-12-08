// SPDX-License-Identifier: Apache-2.0
// U40: whether key as AnyObject is an NSString equal to the raw value.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u40_key_as_anyobject(_ r: Recorder) {
    let o = NSAttributedString.Key("k") as AnyObject
    r.record("nsstring", (o as? NSString).map { $0.isEqual(to: "k") } ?? false)
}
