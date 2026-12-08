// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLQueryItem_copy_with(_ r: Recorder) {
    let reference: (NSURLQueryItem) -> (NSZone?) -> Any = NSURLQueryItem.copy(with:)
    _ = reference
    r.record("compiled", true)
}
