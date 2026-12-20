// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_documentProperties(_ r: Recorder) {
    let _: (UINavigationItem) -> UIDocumentProperties? = { $0.documentProperties }
    let _: (UINavigationItem, UIDocumentProperties?) -> Void = { $0.documentProperties = $1 }
    r.record("compiled", true)
}
