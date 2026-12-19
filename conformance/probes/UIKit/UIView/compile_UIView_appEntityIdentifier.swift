// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import AppIntents
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_appEntityIdentifier(_ r: Recorder) {
    let _: (UIView) -> EntityIdentifier? = { $0.appEntityIdentifier }
    let _: (UIView, EntityIdentifier?) -> Void = { $0.appEntityIdentifier = $1 }
    r.record("compiled", true)
}
