// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_style_raw_values(_ r: Recorder) {
    let styles: [UIFont.TextStyle] = [.largeTitle, .title1, .title2, .title3, .headline, .subheadline, .body, .callout, .footnote, .caption1, .caption2, .extraLargeTitle, .extraLargeTitle2]
    r.record("raw", styles.map { $0.rawValue })
}
