// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class BundleProbeMarker: NSObject {}

func probe_Foundation_Bundle_class_bundle_probe_class(_ r: Recorder) {
    let bundle = Bundle(for: BundleProbeMarker.self)
    r.record("main", bundle === Bundle.main)
    r.record("identifierMatchesMain", bundle.bundleIdentifier == Bundle.main.bundleIdentifier)
    r.record("reused", bundle === Bundle(for: BundleProbeMarker.self))
}
