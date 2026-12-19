// SPDX-License-Identifier: Apache-2.0
import UIKit
import AppIntents
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_appEntityIdentifier(_ r: Recorder) {
    // The oracle compiler rejected the UIView member. Check the related type.
    let _: EntityIdentifier.Type = EntityIdentifier.self
    r.record("identifierTypeCompiles", true)
}
