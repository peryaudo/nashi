// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_ellipse_path_equality(_ r: Recorder) {
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    let ellipse = Path(ellipseIn: rect)
    r.record("same", ellipse == Path(ellipseIn: rect))
    r.record("shape", ellipse == Ellipse().path(in: rect))
    r.record("other", ellipse == Path(ellipseIn: CGRect(x: 6, y: 7, width: 100, height: 60)))
    r.record("rectangle", ellipse == Path(rect))
    let parsed = Path(ellipse.description)
    r.record("parsed", parsed.map { $0 == ellipse } ?? false)
}
