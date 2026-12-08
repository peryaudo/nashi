// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_copy_class_name(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: "v")
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyClassName", NSStringFromClass(type(of: copied)))
    withExtendedLifetime((s, copied)) {}
}
