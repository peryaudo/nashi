// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_any_kinds(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied: Any = s.copy(with: nil)
    r.record("isOptionalObject", copied is AnyObject?)
    r.record("isInt", copied is Int)
    r.record("isString", copied is String)
    r.record("isURLComponentsValue", copied is URLComponents)
    r.record("isNSURLComponents", copied is NSURLComponents)
    withExtendedLifetime((s, copied)) {}
}
