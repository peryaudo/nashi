// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_class_bundle_nsobject(_ r: Recorder) {
    let bundle = Bundle(for: NSObject.self)
    r.record("main", bundle === Bundle.main)
    r.record("identifier", bundle.bundleIdentifier)
    r.record("reused", bundle === Bundle(for: NSObject.self))
}
