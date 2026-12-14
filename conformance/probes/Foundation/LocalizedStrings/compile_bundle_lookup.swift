// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_compile_bundle_lookup(_ r: Recorder) {
    let lookup: (String, String?, String?) -> String = Bundle.main.localizedString(forKey:value:table:)
    _ = lookup
    r.record("compiled", true)
}
