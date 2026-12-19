// SPDX-License-Identifier: Apache-2.0
// G8: the encoding and contents of a CGSize boxed by a KVC getter.
import Foundation
import ProbeKit

private final class SizeHolder: NSObject {
    @objc var size: CGSize = CGSize(width: 3.5, height: 11.25)
}

func probe_Foundation_KVC_g6_size_bytes(_ r: Recorder) {
    let o = SizeHolder()
    let result = o.value(forKey: "size")
    r.record("is_value", result is NSValue)
    guard let value = result as? NSValue else { return }
    r.record("objc_type", String(cString: value.objCType))
    var size = CGSize.zero
    value.getValue(&size, size: MemoryLayout<CGSize>.size)
    r.record("width", Double(size.width))
    r.record("height", Double(size.height))
}
