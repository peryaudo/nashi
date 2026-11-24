// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_Component_equality(_ r: Recorder) {
    r.record("same", Calendar.Component.weekOfYear == Calendar.Component.weekOfYear)
    r.record("weekOfYearVsWeekOfMonth", Calendar.Component.weekOfYear == Calendar.Component.weekOfMonth)
    r.record("yearVsYearForWeekOfYear", Calendar.Component.year == Calendar.Component.yearForWeekOfYear)
}
