// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.description(withLocale:indent:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_description_withLocale_indent(_ r: Recorder) {
    let f: (NSDictionary) -> (Any?, Int) -> String = NSDictionary.description(withLocale:indent:)
    _ = f
    r.record("compiled", true)
}
