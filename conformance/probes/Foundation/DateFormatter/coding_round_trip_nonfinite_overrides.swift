// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_round_trip_nonfinite_overrides(_ r: Recorder) {
    let overrides: [(String, ReferenceWritableKeyPath<DateFormatter, Date?>)] = [
        ("defaultDate", \.defaultDate),
        ("twoDigitStartDate", \.twoDigitStartDate),
        ("gregorianStartDate", \.gregorianStartDate),
    ]
    let intervals: [(String, Double)] = [
        ("nan", .nan),
        ("positiveInfinity", .infinity),
        ("negativeInfinity", -.infinity),
    ]
    for (property, keyPath) in overrides {
        for (kind, interval) in intervals {
            let key = property + "." + kind
            let formatter = DateFormatter()
            let locale = Locale(identifier: "en_US_POSIX")
            let zone = TimeZone(secondsFromGMT: 0)!
            var calendar = Calendar(identifier: .gregorian)
            calendar.locale = locale
            calendar.timeZone = zone
            formatter.locale = locale
            formatter.calendar = calendar
            formatter.timeZone = zone
            formatter[keyPath: keyPath] = Date(timeIntervalSinceReferenceDate: interval)
            let data: Data
            do {
                data = try NSKeyedArchiver.archivedData(withRootObject: formatter, requiringSecureCoding: false)
            } catch {
                r.record(key + ".outcome", "encode threw")
                continue
            }
            do {
                let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
                decoder.requiresSecureCoding = false
                guard let decoded = try decoder.decodeTopLevelObject(forKey: NSKeyedArchiveRootObjectKey) as? DateFormatter else {
                    r.record(key + ".outcome", "no formatter")
                    continue
                }
                r.record(key + ".outcome", "decoded")
                if let value = decoded[keyPath: keyPath]?.timeIntervalSinceReferenceDate {
                    if value.isNaN {
                        r.record(key + ".interval", "nan")
                    } else if value.isInfinite {
                        r.record(key + ".interval", value.sign == .minus ? "negative infinity" : "positive infinity")
                    } else {
                        r.record(key + ".interval", value)
                    }
                } else {
                    r.record(key + ".interval", nil)
                }
            } catch {
                r.record(key + ".outcome", "decode threw")
            }
        }
    }
}
