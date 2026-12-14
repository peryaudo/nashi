// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_names_brief_languages_1(_ r: Recorder) {
    let locales = ["af", "am", "ar", "as", "az", "be", "bg", "bn", "bs", "ca", "cs", "cy", "da", "de_CH", "de_AT", "el", "en_GB", "en_IN", "en_AU"]
    let units: [(NSCalendar.Unit, WritableKeyPath<DateComponents, Int?>)] = [
        (.year, \DateComponents.year),
        (.month, \DateComponents.month),
        (.weekOfMonth, \DateComponents.weekOfMonth),
        (.day, \DateComponents.day),
        (.hour, \DateComponents.hour),
        (.minute, \DateComponents.minute),
        (.second, \DateComponents.second),
    ]
    for id in locales {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: id)
        calendar.timeZone = TimeZone(identifier: "GMT")!
        let f = DateComponentsFormatter()
        f.calendar = calendar
        for (styleName, style) in [("brief", DateComponentsFormatter.UnitsStyle.brief), ("short", .short)] {
            f.unitsStyle = style
            var texts: [String?] = []
            for (unit, path) in units {
                f.allowedUnits = unit
                for value in [1, 2] {
                    var components = DateComponents()
                    components[keyPath: path] = value
                    texts.append(f.string(from: components))
                }
            }
            f.allowedUnits = [.hour, .minute, .second]
            texts.append(f.string(from: DateComponents(hour: 2, minute: 5, second: 30)))
            r.record(id + "_" + styleName, texts)
        }
    }
}
