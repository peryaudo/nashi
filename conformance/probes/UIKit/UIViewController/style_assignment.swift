// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_style_assignment(_ r: Recorder) {
    let styles: [UIModalPresentationStyle] = [.automatic, .none, .fullScreen, .pageSheet, .formSheet, .currentContext, .custom, .overFullScreen, .overCurrentContext, .popover]
    let vc = UIViewController()
    r.record("default", vc.modalPresentationStyle.rawValue)
    r.record("assigned", styles.map { vc.modalPresentationStyle = $0; return vc.modalPresentationStyle.rawValue })
}
