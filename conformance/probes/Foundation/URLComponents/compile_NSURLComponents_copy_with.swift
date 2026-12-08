// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_copy_with(_ r: Recorder) {
    let reference: (NSURLComponents) -> (NSZone?) -> Any = NSURLComponents.copy(with:)
    _ = reference
    r.record("compiled", true)
}
