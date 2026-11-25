// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_equality(_ r: Recorder) {
    let a: ISO8601DateFormatter.Options = [.withYear, .withMonth, .withDay]
    let b: ISO8601DateFormatter.Options = [.withDay, .withYear, .withMonth, .withYear]
    let c: ISO8601DateFormatter.Options = [.withYear, .withMonth]
    r.record("sameMembersOtherOrder", a == b)
    r.record("fewerMembers", a == c)
}
