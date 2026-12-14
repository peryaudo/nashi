// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
import UIKit

func probe_Foundation_Bundle_class_bundle_uikit_identifier(_ r: Recorder) {
    r.record("identifier", Bundle(for: UIView.self).bundleIdentifier)
}
