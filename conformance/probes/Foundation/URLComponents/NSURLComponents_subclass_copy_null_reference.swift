// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_null_reference(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied: Any = s.copy(with: nil)
    r.record("copyCastsToComponents", (copied as? NSURLComponents) != nil)
    withExtendedLifetime((s, copied)) {}
}
