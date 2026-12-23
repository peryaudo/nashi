// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_compile_UIBarButtonItem_SystemItem(_ r: Recorder) {
    let _: UIBarButtonItem.SystemItem.Type = UIBarButtonItem.SystemItem.self
    let _: UIBarButtonItem.SystemItem = .done
    let _: UIBarButtonItem.SystemItem = .cancel
    let _: UIBarButtonItem.SystemItem = .edit
    let _: UIBarButtonItem.SystemItem = .save
    let _: UIBarButtonItem.SystemItem = .add
    let _: UIBarButtonItem.SystemItem = .flexibleSpace
    let _: UIBarButtonItem.SystemItem = .fixedSpace
    let _: UIBarButtonItem.SystemItem = .compose
    let _: UIBarButtonItem.SystemItem = .reply
    let _: UIBarButtonItem.SystemItem = .action
    let _: UIBarButtonItem.SystemItem = .organize
    let _: UIBarButtonItem.SystemItem = .bookmarks
    let _: UIBarButtonItem.SystemItem = .search
    let _: UIBarButtonItem.SystemItem = .refresh
    let _: UIBarButtonItem.SystemItem = .stop
    let _: UIBarButtonItem.SystemItem = .camera
    let _: UIBarButtonItem.SystemItem = .trash
    let _: UIBarButtonItem.SystemItem = .play
    let _: UIBarButtonItem.SystemItem = .pause
    let _: UIBarButtonItem.SystemItem = .rewind
    let _: UIBarButtonItem.SystemItem = .fastForward
    let _: UIBarButtonItem.SystemItem = .undo
    let _: UIBarButtonItem.SystemItem = .redo
    let _: UIBarButtonItem.SystemItem = .close
    let _: UIBarButtonItem.SystemItem = .writingTools
    let _: UIBarButtonItem.SystemItem = .pageCurl
    let _: (Int) -> UIBarButtonItem.SystemItem? = { UIBarButtonItem.SystemItem(rawValue: $0) }
    let _: (UIBarButtonItem.SystemItem) -> Int = { $0.rawValue }
    func require0<T: BitwiseCopyable>(_ type: T.Type) {}
    require0(UIBarButtonItem.SystemItem.self)
    func require1<T: Equatable>(_ type: T.Type) {}
    require1(UIBarButtonItem.SystemItem.self)
    func require2<T: Hashable>(_ type: T.Type) {}
    require2(UIBarButtonItem.SystemItem.self)
    func require3<T: RawRepresentable>(_ type: T.Type) {}
    require3(UIBarButtonItem.SystemItem.self)
    func require4<T: Sendable>(_ type: T.Type) {}
    require4(UIBarButtonItem.SystemItem.self)
    func require5<T: SendableMetatype>(_ type: T.Type) {}
    require5(UIBarButtonItem.SystemItem.self)
    r.record("compiled", true)
}
