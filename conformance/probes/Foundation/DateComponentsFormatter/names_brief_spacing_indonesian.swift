// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_spacing_indonesian(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "id")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar

    let units: [(NSCalendar.Unit, WritableKeyPath<DateComponents, Int?>)] = [
        (.year, \DateComponents.year),
        (.month, \DateComponents.month),
        (.weekOfMonth, \DateComponents.weekOfMonth),
        (.day, \DateComponents.day),
        (.hour, \DateComponents.hour),
        (.minute, \DateComponents.minute),
        (.second, \DateComponents.second),
    ]
    let quantities = [0, 1, 2, 3, 4, 5, 6, 10, 11, 21, 1001]
    for (name, style) in [("brief", DateComponentsFormatter.UnitsStyle.brief), ("short", .short)] {
        f.unitsStyle = style
        for (index, (unit, path)) in units.enumerated() {
            f.allowedUnits = unit
            r.record(name + "_single_" + String(index), quantities.map { value in
                var components = DateComponents()
                components[keyPath: path] = value
                return f.string(from: components)
            })
        }
        for length in 2...units.count {
            for start in 0...(units.count - length) {
                let fields = units[start..<(start + length)]
                f.allowedUnits = fields.reduce(into: []) { $0.insert($1.0) }
                r.record(name + "_list_" + String(length) + "_" + String(start), [1, 2, 3, 5, 6, 11].map { value in
                    var components = DateComponents()
                    for (_, path) in fields {
                        components[keyPath: path] = value
                    }
                    return f.string(from: components)
                })
            }
        }
    }
}
