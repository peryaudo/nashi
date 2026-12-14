// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_class_bundle_nsstring(_ r: Recorder) {
    let bundle = Bundle(for: NSString.self)
    r.record("main", bundle === Bundle.main)
    r.record("identifier", bundle.bundleIdentifier)
    r.record("reused", bundle === Bundle(for: NSString.self))
}
