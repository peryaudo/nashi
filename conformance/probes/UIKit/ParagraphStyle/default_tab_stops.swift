// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_default_tab_stops(_ r: Recorder) {
    let stops = NSParagraphStyle.default.tabStops
    r.record("count", stops.count)
    r.record("locations", stops.map { $0.location })
    r.record("alignments", stops.map { $0.alignment.rawValue })
    r.record("optionKeys", stops.map { $0.options.keys.map { $0.rawValue }.sorted() })
}
