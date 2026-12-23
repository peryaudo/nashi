// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_cedar_lantern_turning(_ r: Recorder) {
    let view = UIImageView()
    r.record("default", view.preferredSymbolConfiguration == nil)
    let c = UIImage.SymbolConfiguration(textStyle: .headline)
    view.preferredSymbolConfiguration = c
    r.record("values", [view.preferredSymbolConfiguration === c, view.image == nil])
    view.preferredSymbolConfiguration = nil
    r.record("reset", view.preferredSymbolConfiguration == nil)
}
