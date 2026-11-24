// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_members_enums(_ r: Recorder) {
    let styles: [DateFormatter.Style] = [.none, .short, .medium, .long, .full]
    let behaviors: [DateFormatter.Behavior] = [.default, .behavior10_4]
    let style: DateFormatter.Style? = DateFormatter.Style(rawValue: styles[1].rawValue)
    let behavior: DateFormatter.Behavior? = DateFormatter.Behavior(rawValue: behaviors[1].rawValue)
    let styleRaw: UInt = styles[0].rawValue
    let behaviorRaw: UInt = behaviors[0].rawValue
    _ = (style, behavior, styleRaw, behaviorRaw)
    r.record("count", styles.count + behaviors.count)
}
