// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SizedView: UIView {
    var content = CGSize(width: 40, height: 20)
    override var intrinsicContentSize: CGSize { content }
}

@MainActor
func probe_UIKit_LayoutConstraints_content_priorities_of_plain_and_sized_views(_ r: Recorder) {
    let plain = UIView()
    let custom = SizedView(frame: .zero)
    let both: [(String, UIView)] = [("plain", plain), ("custom", custom)]
    for (key, view) in both {
        r.record(key, [
            Double(view.contentHuggingPriority(for: .horizontal).rawValue),
            Double(view.contentHuggingPriority(for: .vertical).rawValue),
            Double(view.contentCompressionResistancePriority(for: .horizontal).rawValue),
            Double(view.contentCompressionResistancePriority(for: .vertical).rawValue)])
    }
    r.record("plainIntrinsic", [Double(plain.intrinsicContentSize.width), Double(plain.intrinsicContentSize.height)])
}
