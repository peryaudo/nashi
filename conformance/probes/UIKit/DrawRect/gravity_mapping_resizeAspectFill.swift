// SPDX-License-Identifier: Apache-2.0
import UIKit
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_gravity_mapping_resizeAspectFill(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 0, y: 0, width: 60, height: 40))
    v.contentMode = .scaleToFill
    v.layer.needsDisplayOnBoundsChange = false
    v.layer.contentsGravity = .resizeAspectFill
    r.record("modeAfterGravity", v.contentMode.rawValue)
    r.record("flagAfterGravity", v.layer.needsDisplayOnBoundsChange)
    v.layer.needsDisplayOnBoundsChange = true
    r.record("modeAfterFlagSet", v.contentMode.rawValue)
    r.record("gravityAfterFlagSet", v.layer.contentsGravity.rawValue)
    v.layer.needsDisplayOnBoundsChange = false
    r.record("modeAfterFlagCleared", v.contentMode.rawValue)
    r.record("gravityAfterFlagCleared", v.layer.contentsGravity.rawValue)
}
