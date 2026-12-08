// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_optional_is_nil(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied: Any = s.copy(with: nil)
    let asOptional = copied as? AnyObject
    r.record("castIsNil", asOptional == nil)
    withExtendedLifetime((s, copied)) {}
}
