// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_any_kinds_plain(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    s.path = "/a"
    let copied: Any = s.copy(with: nil)
    r.record("isOptionalSub", copied is Sub?)
    r.record("isBool", copied is Bool)
    r.record("isArray", copied is [Any])
    r.record("isNSObject", copied is NSObject)
    withExtendedLifetime((s, copied)) {}
}
