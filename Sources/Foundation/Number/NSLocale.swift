// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nslocale: the class and
// https://developer.apple.com/documentation/foundation/nslocale/init(localeidentifier:), which
// make an object that `NSNumber.description(withLocale:)` reads as the locale of that
// identifier. Its other members are not declared.

import ObjectiveC
import FoundationEssentials

@objc(NSLocale)
open class NSLocale: NSObject {
    internal let locale: Locale

    @objc(initWithLocaleIdentifier:)
    public init(localeIdentifier string: String) {
        locale = Locale(identifier: string)
        super.init()
    }
}
