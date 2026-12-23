// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_prepare_once_and_twice_returns(_ r: Recorder) {
    let generators: [(String, UIFeedbackGenerator)] = [
        ("impact", UIImpactFeedbackGenerator(style: .medium)),
        ("notification", UINotificationFeedbackGenerator()),
        ("selection", UISelectionFeedbackGenerator()),
    ]
    for (name, generator) in generators {
        generator.prepare()
        r.record(name + "_once", true)
        generator.prepare()
        r.record(name + "_twice", true)
    }
}
