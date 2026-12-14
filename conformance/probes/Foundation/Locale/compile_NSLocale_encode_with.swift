// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_encode_with(_ r: Recorder) {
    let encode: (NSLocale) -> (NSCoder) -> Void = NSLocale.encode(with:)
    _ = encode
    r.record("compiled", true)
}
