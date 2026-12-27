// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

@MainActor
@objc(UITextPosition)
open class UITextPosition: NSObject {}

@MainActor
@objc(UITextRange)
open class UITextRange: NSObject {
    open var start: UITextPosition { nashiUnimplemented("UITextRange.start") }
    open var end: UITextPosition { nashiUnimplemented("UITextRange.end") }
    open var isEmpty: Bool { nashiUnimplemented("UITextRange.isEmpty") }
}

@MainActor
internal final class FieldTextPosition: UITextPosition {
    weak var field: UITextField?
    let offset: Int

    init(field: UITextField, offset: Int) {
        self.field = field
        self.offset = offset
    }
}

@MainActor
internal final class FieldTextRange: UITextRange {
    private let first: FieldTextPosition
    private let last: FieldTextPosition

    init(_ first: FieldTextPosition, _ last: FieldTextPosition) {
        (self.first, self.last) = first.offset <= last.offset ? (first, last) : (last, first)
    }

    override var start: UITextPosition { first }
    override var end: UITextPosition { last }
    override var isEmpty: Bool { first.offset == last.offset }
}
