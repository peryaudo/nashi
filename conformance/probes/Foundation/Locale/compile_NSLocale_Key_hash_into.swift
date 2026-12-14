// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_Key_hash_into(_ r: Recorder) {
    let hash: (NSLocale.Key) -> (inout Hasher) -> Void = NSLocale.Key.hash(into:)
    _ = hash
    r.record("compiled", true)
}
