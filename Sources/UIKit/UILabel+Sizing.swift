// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
internal import NashiRuntime

extension UILabel {
    // One line that fits is as wide as its text and as high as its font's line, each rounded up to
    // a pixel (UIKit/SystemFont/named_round_gothic_label_sizes, named_app_font_metrics). Empty,
    // broken and cut text are not recorded.
    internal func nashiSizeThatFits(_ proposal: CGSize) -> CGSize {
        let member = "UILabel.sizeThatFits(_:)"
        guard let text, !text.isEmpty, !text.contains(where: \.isNewline) else { nashiUnimplemented(member) }
        let scale = window?.screen.scale ?? UIScreen.main.scale
        func pixels(_ length: CGFloat) -> CGFloat { (length * scale - 0.001).rounded(.up) / scale }
        let width = pixels((text as NSString).size(withAttributes: [.font: font!]).width)
        let height = pixels(font.lineHeight)
        guard width <= proposal.width, height <= proposal.height else { nashiUnimplemented(member) }
        return CGSize(width: width, height: height)
    }
}
