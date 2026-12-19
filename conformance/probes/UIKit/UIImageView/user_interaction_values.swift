// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_user_interaction_values(_ r: Recorder) {
    let view = UIImageView(image: UIImage())
    r.record("initial", view.isUserInteractionEnabled)
    view.isUserInteractionEnabled = true
    view.isHighlighted = true
    r.record("highlighted", view.isUserInteractionEnabled)
    view.image = nil
    r.record("clearedImage", view.isUserInteractionEnabled)
    view.isUserInteractionEnabled = false
    r.record("disabled", view.isUserInteractionEnabled)
}
