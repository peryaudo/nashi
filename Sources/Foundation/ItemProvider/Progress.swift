// SPDX-License-Identifier: Apache-2.0
// The class Progress (https://developer.apple.com/documentation/foundation/progress), declared
// without members so that the load and register methods of NSItemProvider can name it
// (docs/spec/Foundation/NSItemProvider.md, "What Nashi declares"). Its entry stays in
// Foundation/TypeIndex; its members belong to a later area.

import ObjectiveC

@objc(NSProgress)
open class Progress: NSObject {}
