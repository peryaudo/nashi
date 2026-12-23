// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_integer_round_trip_of_kind_enumerations(_ r: Recorder) {
    typealias Style = UIImpactFeedbackGenerator.FeedbackStyle
    typealias Kind = UINotificationFeedbackGenerator.FeedbackType
    for raw in [-1000, 7, 11, 1 << 20] {
        r.record("style_\(raw)", Style(rawValue: raw).map { "\($0.rawValue)" } ?? "nil")
        r.record("kind_\(raw)", Kind(rawValue: raw).map { "\($0.rawValue)" } ?? "nil")
    }
    r.record("rigid_back", Style(rawValue: Style.rigid.rawValue) == .rigid)
    r.record("warning_back", Kind(rawValue: Kind.warning.rawValue) == .warning)
    r.record("style_hashes_distinct", Set<Style>([.light, .medium, .heavy, .soft, .rigid]).count)
}
