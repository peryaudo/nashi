// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_class_name(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyClassName", NSStringFromClass(type(of: copied)))
    r.record("copyIsNull", copied is NSNull)
    withExtendedLifetime((s, copied)) {}
}
