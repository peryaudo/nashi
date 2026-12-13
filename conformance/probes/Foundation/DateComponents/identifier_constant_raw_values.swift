// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_identifier_constant_raw_values(_ r: Recorder) {
    let all: [(String, NSCalendar.Identifier)] = [("gregorian", .gregorian), ("buddhist", .buddhist), ("chinese", .chinese), ("coptic", .coptic), ("ethiopicAmeteMihret", .ethiopicAmeteMihret), ("ethiopicAmeteAlem", .ethiopicAmeteAlem), ("hebrew", .hebrew), ("ISO8601", .ISO8601), ("indian", .indian), ("islamic", .islamic), ("islamicCivil", .islamicCivil), ("japanese", .japanese), ("persian", .persian), ("republicOfChina", .republicOfChina), ("islamicTabular", .islamicTabular), ("islamicUmmAlQura", .islamicUmmAlQura)]
    for (name, id) in all { r.record(name, id.rawValue) }
}
