// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_current_bridge_equality(_ r: Recorder) {
    let current = Locale.current
    let explicit = NSLocale(localeIdentifier: current.identifier)
    let fixedBridge = current as NSLocale
    let autoupdatingBridge = Locale.autoupdatingCurrent as NSLocale

    r.record("fixedEqual", fixedBridge.isEqual(explicit))
    r.record("explicitEqualFixed", explicit.isEqual(fixedBridge))
    r.record("fixedHashEqual", fixedBridge.hash == explicit.hash)
    r.record("autoupdatingEqual", autoupdatingBridge.isEqual(explicit))
    r.record("explicitEqualAutoupdating", explicit.isEqual(autoupdatingBridge))
    r.record("autoupdatingHashEqual", autoupdatingBridge.hash == explicit.hash)
}
