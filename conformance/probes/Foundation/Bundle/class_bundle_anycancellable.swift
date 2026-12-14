// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
import Combine

func probe_Foundation_Bundle_class_bundle_anycancellable(_ r: Recorder) {
    let bundle = Bundle(for: AnyCancellable.self)
    r.record("identifier", bundle.bundleIdentifier)
    r.record("main", bundle === Bundle.main)
    r.record("foundation", bundle === Bundle(for: NSString.self))
}
