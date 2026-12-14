// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class AlternateBundleProbeMarker: NSObject {}

func probe_Foundation_Bundle_class_bundle_other_probe_class(_ r: Recorder) {
    let main = Bundle.main
    let bundle = Bundle(for: AlternateBundleProbeMarker.self)
    r.record("main", bundle === main)
    r.record("identifier", bundle.bundleIdentifier)
    r.record("reused", bundle === Bundle(for: AlternateBundleProbeMarker.self))
}
