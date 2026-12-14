// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_main_info(_ r: Recorder) {
    let main = Bundle.main
    r.record("identifier", main.bundleIdentifier)
    r.record("hasIdentifierKey", main.infoDictionary?["CFBundleIdentifier"] != nil)
    r.record("objectMatchesIdentifier", main.object(forInfoDictionaryKey: "CFBundleIdentifier") as? String == main.bundleIdentifier)
}
