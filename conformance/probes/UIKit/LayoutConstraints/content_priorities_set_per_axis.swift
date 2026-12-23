// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_content_priorities_set_per_axis(_ r: Recorder) {
    let view = UIView()
    view.setContentHuggingPriority(UILayoutPriority(123), for: .horizontal)
    view.setContentCompressionResistancePriority(UILayoutPriority(456), for: .vertical)
    r.record("hugging", [Double(view.contentHuggingPriority(for: .horizontal).rawValue),
                         Double(view.contentHuggingPriority(for: .vertical).rawValue)])
    r.record("compression", [Double(view.contentCompressionResistancePriority(for: .horizontal).rawValue),
                             Double(view.contentCompressionResistancePriority(for: .vertical).rawValue)])
    view.setContentHuggingPriority(.required, for: .vertical)
    r.record("required", Double(view.contentHuggingPriority(for: .vertical).rawValue))
}
