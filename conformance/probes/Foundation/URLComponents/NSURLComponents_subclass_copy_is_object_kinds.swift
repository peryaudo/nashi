// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_is_object_kinds(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyIsNSObject", copied is NSObject)
    r.record("copyIsNSNull", copied is NSNull)
    r.record("copyIsNSURLQueryItem", copied is NSURLQueryItem)
    r.record("copyIsNSCopying", copied is NSCopying)
    withExtendedLifetime((s, copied)) {}
}
