// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_class_name(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied: Any = s.copy(with: nil)
    let asObject = copied as? AnyObject
    r.record("copyClassName", asObject.map { NSStringFromClass(type(of: $0)) } ?? "nil")
    withExtendedLifetime((s, copied)) {}
}
