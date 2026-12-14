// SPDX-License-Identifier: Apache-2.0
// S6: the answers of the two requirements called directly.
import Foundation
import ProbeKit

private final class Custom: NSObject, NSKeyValueObservingCustomization, @unchecked Sendable {
    nonisolated(unsafe) static var autoCalls = 0
    nonisolated(unsafe) static var pathCalls = 0
    @objc dynamic var value: Int = 1
    @objc dynamic var source: Int = 10
    @objc var doubled: Int { source * 2 }
    static func automaticallyNotifiesObservers(for key: AnyKeyPath) -> Bool {
        autoCalls += 1
        return key != \Custom.value
    }
    static func keyPathsAffectingValue(for key: AnyKeyPath) -> Set<AnyKeyPath> {
        pathCalls += 1
        return key == \Custom.doubled ? [\Custom.source] : []
    }
}

func probe_Foundation_KVO_u24_customization_direct(_ r: Recorder) {
    r.record("value", Custom.automaticallyNotifiesObservers(for: \Custom.value))
    r.record("source", Custom.automaticallyNotifiesObservers(for: \Custom.source))
    r.record("doubled_paths", Custom.keyPathsAffectingValue(for: \Custom.doubled).count)
    r.record("value_paths", Custom.keyPathsAffectingValue(for: \Custom.value).count)
}
