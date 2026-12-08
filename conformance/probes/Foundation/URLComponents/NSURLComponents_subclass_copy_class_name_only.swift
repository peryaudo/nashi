// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_class_name_only(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyClassName", NSStringFromClass(type(of: copied)))
    withExtendedLifetime((s, copied)) {}
}
