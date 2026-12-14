// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_main_info(_ r: Recorder) {
    let main = Bundle.main
    let dictionaryIdentifier = main.infoDictionary?["CFBundleIdentifier"] as? String
    r.record("dictionaryMatchesIdentifier", dictionaryIdentifier == main.bundleIdentifier)
    r.record("objectMatchesIdentifier", main.object(forInfoDictionaryKey: "CFBundleIdentifier") as? String == main.bundleIdentifier)
}
