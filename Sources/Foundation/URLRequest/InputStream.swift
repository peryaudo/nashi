// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
import ObjectiveC

@objc(NSInputStream)
open class InputStream: NSObject {
    private let sourceData: Data

    @objc(initWithData:)
    public convenience init(data: Data) {
        self.init(sourceData: data)
    }

    private init(sourceData: Data) {
        self.sourceData = sourceData
        super.init()
    }
}
