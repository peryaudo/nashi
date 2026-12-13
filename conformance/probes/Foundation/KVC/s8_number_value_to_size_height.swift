// SPDX-License-Identifier: Apache-2.0
// S8: the height a CGSize setter receives from an NSNumber.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 2, height: 3)
}

func probe_Foundation_KVC_s8_number_value_to_size_height(_ r: Recorder) {
    let o = Holder()
    o.setValue(NSNumber(value: -2.5), forKey: "v")
    // The initial height, the boxed double (-2.5) and zero tell the answers
    // apart. The oracle's repeated runs reject an unstable value.
    r.record("height", Double(o.v.height))
}
