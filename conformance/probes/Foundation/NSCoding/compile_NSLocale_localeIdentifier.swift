// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSLocale.localeIdentifier: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSLocale_localeIdentifier(_ r: Recorder) {
    let path: KeyPath<NSLocale, String> = \NSLocale.localeIdentifier
    _ = path
    r.record("compiled", true)
}
