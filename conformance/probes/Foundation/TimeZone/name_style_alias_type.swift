// SPDX-License-Identifier: Apache-2.0
// U27.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_name_style_alias_type(_ r: Recorder) {
    r.record("same", TimeZone.NameStyle.self == NSTimeZone.NameStyle.self)
}
