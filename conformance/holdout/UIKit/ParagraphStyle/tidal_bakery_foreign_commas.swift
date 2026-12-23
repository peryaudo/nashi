// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_tidal_bakery_foreign_commas(_ r: Recorder) {
    for identifier in ["it_IT", "ja_JP", "en_GB", "pt_BR", "de_CH"] {
        let set = NSTextTab.columnTerminators(for: Locale(identifier: identifier))
        r.record(identifier + ".period", set.contains("."))
        r.record(identifier + ".comma", set.contains(","))
        r.record(identifier + ".apostrophe", set.contains("'"))
    }
}
