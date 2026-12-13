// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSLocale: NSSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSLocale_conforms_nssecurecoding(_ r: Recorder) {
    let value: any NSSecureCoding.Type = NSLocale.self
    _ = value
    r.record("compiled", true)
}
